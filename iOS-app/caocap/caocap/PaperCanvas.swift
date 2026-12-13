//
//  PaperCanvas.swift
//  caocap
//
//  The canvas: Apple's PaperKit, shown inside SwiftUI.
//

import SwiftUI
import PaperKit
import PencilKit

/// Lets SwiftUI show PaperKit's canvas, which is a UIKit view controller.
struct PaperCanvas: UIViewControllerRepresentable {

    /// Runs once, when the canvas first appears.
    func makeUIViewController(context: Context) -> PaperMarkupViewController {
        // The paper starts big (about 14 screens across) and grows when you
        // get near an edge, so it feels endless. 14,400 = 600 dots of 24 pt.
        let markup = PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 14_400, height: 14_400))

        let controller = PaperMarkupViewController(markup: markup, supportedFeatureSet: .latest)
        controller.zoomRange = 0.25...4

        // The dots sit on PaperKit's background layer (contentView),
        // and the coordinator moves them whenever the canvas scrolls or zooms.
        let coordinator = context.coordinator
        coordinator.background.frame = markup.bounds
        coordinator.background.addSubview(coordinator.dots)
        controller.contentView = coordinator.background
        controller.delegate = coordinator

        // Apple's tool palette: pens, colors, eraser, lasso, undo.
        let toolPicker = PKToolPicker()
        toolPicker.addObserver(controller)  // the canvas hears which tool is picked
        controller.pencilKitResponderState.activeToolPicker = toolPicker
        controller.pencilKitResponderState.toolPickerVisibility = .visible

        // The palette only shows for the active (first responder) view.
        // Wait until the canvas is on screen, then make it active.
        DispatchQueue.main.async {
            controller.becomeFirstResponder()
        }
        return controller
    }

    /// Runs when SwiftUI's data changes. Nothing to pass along yet.
    func updateUIViewController(_ controller: PaperMarkupViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
}

extension PaperCanvas {

    /// Hears from the canvas while it scrolls or zooms. It moves the dots
    /// along, and grows the paper before you reach an edge.
    @MainActor
    final class Coordinator: PaperMarkupViewController.Delegate {
        let background = UIView()
        let dots = DotGridView()

        /// Paper is added in steps of 2,400 pt: 100 dots, so the dot grid never jumps.
        let growthStep: CGFloat = 2_400

        /// Whether the view has been moved to its starting spot yet.
        private var placedStartView = false

        /// True while we change the paper ourselves, so we don't react to our own change.
        private var isGrowing = false

        /// The visible area's size, and when it last changed. The size changes
        /// only when you zoom (or turn the iPad), never when you just scroll.
        private var lastVisibleSize: CGSize = .zero
        private var lastSizeChange: CFTimeInterval = 0

        /// How long the size must stay still before growing right away is safe.
        let settleTime: CFTimeInterval = 0.3

        /// A growth check waiting for the zoom to stand still.
        private var pendingGrowth: DispatchWorkItem?

        /// PaperKit calls this on every frame of a scroll or zoom.
        func paperMarkupViewControllerDidChangeContentVisibleFrame(_ controller: PaperMarkupViewController) {
            let visibleSize = controller.contentVisibleFrame.size
            let now = CACurrentMediaTime()
            if visibleSize != lastVisibleSize {
                lastVisibleSize = visibleSize
                lastSizeChange = now
            }

            if !placedStartView {
                placeStartView(controller)
            } else if now - lastSizeChange >= settleTime {
                growIfNeeded(controller)  // just scrolling: grow right away
            } else {
                // Zooming, or bouncing back from a zoom: the animation controls
                // the view's position and would undo our shift, so wait until
                // it stands still. (PaperKit's zoomScale stays at its limit
                // during the bounce, so we watch the visible size instead.)
                growWhenZoomSettles(controller)
            }
            dots.follow(visibleFrame: controller.contentVisibleFrame,
                        zoom: controller.scrollConfiguration.zoomScale)
        }

        /// Opens the board right of center, with more room to the left and
        /// below, because Arabic writing moves leftward.
        private func placeStartView(_ controller: PaperMarkupViewController) {
            let visible = controller.contentVisibleFrame
            guard let paper = controller.markup?.bounds.size, visible.width > 0 else { return }
            placedStartView = true

            let spareWidth = paper.width - visible.width
            let spareHeight = paper.height - visible.height
            controller.contentVisibleFrame = CGRect(x: spareWidth * 2 / 3,   // 2/3 of the room on the left
                                                    y: spareHeight * 1 / 3,  // 1/3 of the room above
                                                    width: visible.width,
                                                    height: visible.height)
        }

        /// Keeps at least one screen of paper beyond what you see, on every side.
        /// The paper only grows, never shrinks.
        private func growIfNeeded(_ controller: PaperMarkupViewController) {
            guard !isGrowing, var markup = controller.markup else { return }

            // PaperKit measures the visible area from the paper's top-left
            // corner, so the paper itself is (0, 0, its size) in that same space.
            let visible = controller.contentVisibleFrame
            let paper = CGRect(origin: .zero, size: markup.bounds.size)

            // The area we want covered: what you see, plus one screen on every side.
            let wanted = visible.insetBy(dx: -visible.width, dy: -visible.height)

            // How much paper each side is missing, rounded up to whole steps.
            let left = steps(for: paper.minX - wanted.minX)
            let top = steps(for: paper.minY - wanted.minY)
            let right = steps(for: wanted.maxX - paper.maxX)
            let bottom = steps(for: wanted.maxY - paper.maxY)
            guard left + top + right + bottom > 0 else { return }

            isGrowing = true
            defer { isGrowing = false }

            // Make the paper bigger. Growing left or up moves its corner out.
            let old = markup.bounds
            markup.bounds = CGRect(x: old.minX - left,
                                   y: old.minY - top,
                                   width: old.width + left + right,
                                   height: old.height + top + bottom)
            controller.markup = markup  // about 1 ms; undo and selection are kept

            // The corner moved, so everything would jump right/down by the same
            // amount. Move the view along with it, and nothing seems to move.
            if left > 0 || top > 0 {
                controller.contentVisibleFrame = visible.offsetBy(dx: left, dy: top)
            }
            background.frame = CGRect(origin: .zero, size: markup.bounds.size)
        }

        /// Checks for growth once nothing has moved for a moment. Every new
        /// frame cancels the waiting check and starts the wait again.
        private func growWhenZoomSettles(_ controller: PaperMarkupViewController) {
            pendingGrowth?.cancel()
            let check = DispatchWorkItem { [weak self, weak controller] in
                guard let self, let controller else { return }
                self.growIfNeeded(controller)
            }
            pendingGrowth = check
            DispatchQueue.main.asyncAfter(deadline: .now() + settleTime, execute: check)
        }

        /// Turns a shortfall into whole growth steps (0 if nothing is missing).
        private func steps(for shortfall: CGFloat) -> CGFloat {
            shortfall > 0 ? (shortfall / growthStep).rounded(.up) * growthStep : 0
        }
    }
}
