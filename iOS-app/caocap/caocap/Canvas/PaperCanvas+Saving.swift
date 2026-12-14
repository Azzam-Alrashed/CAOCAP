//
//  PaperCanvas+Saving.swift
//  caocap
//
//  Saving the board as you go: the drawings, and where you were looking.
//  The files themselves are handled by BoardStore (Board/BoardStore.swift).
//

import UIKit
import PaperKit

extension PaperCanvas.Coordinator {

    /// How long things must stay still before saving: about a second after
    /// you stop drawing or scrolling. Saving on every stroke would be wasted
    /// work; a second is short enough that almost nothing can be lost.
    static let saveDelay: TimeInterval = 1

    /// Starts listening for edits and for the window going to the
    /// background (home screen, app switcher, or being closed).
    func startSaving(_ controller: PaperMarkupViewController) {
        savingController = controller
        backgroundObserver = NotificationCenter.default.addObserver(
            forName: UIScene.didEnterBackgroundNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            // The notification comes on the main thread (queue: .main),
            // where the coordinator lives.
            MainActor.assumeIsolated { self?.saveWhenLeaving() }
        }
    }

    // MARK: - Hearing about edits

    /// PaperKit calls this after every edit: a stroke, a shape, an erase,
    /// an undo.
    func paperMarkupViewControllerDidChangeMarkup(_ controller: PaperMarkupViewController) {
        boardChanged = true
        saveSoon()
    }

    // MARK: - Saving

    /// Saves once nothing has changed for `saveDelay`. Every new change
    /// restarts the wait.
    func saveSoon() {
        pendingSave?.cancel()
        let save = DispatchWorkItem { [weak self] in self?.saveNow() }
        pendingSave = save
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.saveDelay, execute: save)
    }

    /// Saves right away. The drawings are only saved when they changed;
    /// the view (spot and zoom) is tiny and always saved.
    @discardableResult
    func saveNow() -> Task<Bool, Never>? {
        pendingSave?.cancel()
        pendingSave = nil
        guard let controller = savingController, hasPlacedStartView else { return nil }

        let board = boardChanged ? controller.markup : nil
        boardChanged = false
        let save = store.save(board: board, view: currentView(controller))
        if board != nil {
            // If the board could not be saved (the iPad is full, say), mark
            // it as changed again, so the next save tries once more.
            Task { [weak self] in
                if await save.value == false { self?.boardChanged = true }
            }
        }
        return save
    }

    /// The app is going to the background (home screen, app switcher, or
    /// about to be closed). Save now, and ask iOS for a little extra time
    /// so the save can finish before the app is paused.
    private func saveWhenLeaving() {
        let app = UIApplication.shared
        var extraTime = UIBackgroundTaskIdentifier.invalid
        extraTime = app.beginBackgroundTask(withName: "Save board") {
            // Out of time: iOS asks us to stop. The last full save stays on disk.
            app.endBackgroundTask(extraTime)
            extraTime = .invalid
        }
        let save = saveNow()
        Task {
            _ = await save?.value
            if extraTime != .invalid {
                app.endBackgroundTask(extraTime)
                extraTime = .invalid
            }
        }
    }

    // MARK: - Where you are looking

    /// The paper point at the middle of the screen, and the zoom.
    private func currentView(_ controller: PaperMarkupViewController) -> BoardStore.SavedView {
        let visible = controller.contentVisibleFrame
        return BoardStore.SavedView(center: CGPoint(x: visible.midX, y: visible.midY),
                                    zoom: controller.scrollConfiguration.zoomScale)
    }

    /// Opens the board on the saved spot and zoom. The screen may have a
    /// different size than last time (the iPad turned), so we keep the
    /// middle point and the zoom, and work out the visible area from them.
    func restore(_ saved: BoardStore.SavedView, in controller: PaperMarkupViewController) {
        let visible = controller.contentVisibleFrame
        let zoomNow = controller.scrollConfiguration.zoomScale
        // Stay inside the zoom limits, in case they changed since last time.
        let zoom = min(max(saved.zoom, controller.zoomRange.lowerBound),
                       controller.zoomRange.upperBound)
        guard zoomNow > 0, zoom > 0 else { return }

        // Zooming in by 2 shows half as much paper.
        let width = visible.width * zoomNow / zoom
        let height = visible.height * zoomNow / zoom
        controller.contentVisibleFrame = CGRect(x: saved.center.x - width / 2,
                                                y: saved.center.y - height / 2,
                                                width: width, height: height)
    }
}
