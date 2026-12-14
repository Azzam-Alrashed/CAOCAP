//
//  PaperCanvas+Coordinator.swift
//  caocap
//
//  The canvas's listener: what happens while you scroll or zoom.
//  It moves the dots along, places the starting view, and grows the paper.
//

import UIKit
import PaperKit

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
        var hasPlacedStartView = false

        /// True while we change the paper ourselves, so we don't react to our own change.
        private var isGrowing = false

        /// The visible area's size at its last real change, and when that was.
        /// The size changes when you zoom, turn the iPad or resize the window.
        /// At most zoom levels PaperKit's numbers also flicker by a tiny
        /// rounding error while you only scroll, so a change only counts when
        /// it is bigger than `sizeTolerance`. Small changes add up until they
        /// count.
        private var lastVisibleSize: CGSize = .zero
        private var lastSizeChange: CFTimeInterval = 0

        /// The smallest size change that counts, in points. A real zoom or
        /// rotation changes the size by far more; the rounding flicker by
        /// far less (under a billionth of a point).
        let sizeTolerance: CGFloat = 0.01

        /// How long the size must stay still before growing right away is safe.
        let settleTime: CFTimeInterval = 0.3

        /// A growth check waiting for the zoom to stand still.
        private var pendingGrowth: DispatchWorkItem?

        /// The Note button in the palette (NoteTool.swift).
        let noteTool = NoteTool()

        /// THROWAWAY TEST: the AI pointer probe (AIPointerProbe.swift).
        let pointerProbe = AIPointerProbe()

        // MARK: Saving (the work is in PaperCanvas+Saving.swift)

        /// Saves and loads the board's files.
        let store = BoardStore()

        /// Where you were looking last time, or nil on first launch.
        /// Read once, when the board opens.
        lazy var savedView = store.loadView()

        /// The canvas being saved. weak: the coordinator must not keep the
        /// canvas alive on its own.
        weak var savingController: PaperMarkupViewController?

        /// True when the drawings changed since the last save.
        var boardChanged = false

        /// A save waiting for things to stay still for a moment.
        var pendingSave: DispatchWorkItem?

        /// Our listener for "the app went to the background".
        var backgroundObserver: NSObjectProtocol?

        // MARK: - Following scroll and zoom

        /// PaperKit calls this whenever the visible area may have changed:
        /// scrolling, zooming, layout (first appearance, rotation, window
        /// resize), and while we change the paper ourselves, which is why
        /// `isGrowing` exists.
        func paperMarkupViewControllerDidChangeContentVisibleFrame(_ controller: PaperMarkupViewController) {
            let visibleSize = controller.contentVisibleFrame.size
            let now = CACurrentMediaTime()
            // How far the size is from the last one we stored.
            // abs: the distance, never negative.
            let widthChange = abs(visibleSize.width - lastVisibleSize.width)
            let heightChange = abs(visibleSize.height - lastVisibleSize.height)
            if widthChange > sizeTolerance || heightChange > sizeTolerance {  // ||: or
                lastVisibleSize = visibleSize
                lastSizeChange = now
            }

            if !hasPlacedStartView {
                placeStartView(controller)
            } else {
                saveSoon()  // remember where you are looking

                if now - lastSizeChange >= settleTime {
                    growIfNeeded(controller)  // just scrolling: grow right away
                } else {
                    // Zooming, or bouncing back from a zoom: the animation controls
                    // the view's position and would undo our shift, so wait until
                    // it stands still.
                    // (PaperKit's zoomScale stays at its limit during the bounce,
                    // so we watch the visible size instead.)
                    growWhenZoomSettles(controller)
                }
            }
            dots.follow(visibleFrame: controller.contentVisibleFrame,
                        zoom: controller.scrollConfiguration.zoomScale)
        }

        // MARK: - Where the board opens

        /// Opens the board where you left it. On first launch, it opens
        /// right of center, with more room to the left and below, because
        /// Arabic writing moves leftward.
        private func placeStartView(_ controller: PaperMarkupViewController) {
            let visible = controller.contentVisibleFrame
            guard let paper = controller.markup?.bounds.size, visible.width > 0 else { return }
            hasPlacedStartView = true

            if let saved = savedView {
                restore(saved, in: controller)
                return
            }

            let spareWidth = paper.width - visible.width
            let spareHeight = paper.height - visible.height
            controller.contentVisibleFrame = CGRect(x: spareWidth * 2 / 3,   // 2/3 of the room on the left
                                                    y: spareHeight * 1 / 3,  // 1/3 of the room above
                                                    width: visible.width,
                                                    height: visible.height)
        }

        // MARK: - Growing the paper

        /// Keeps at least one screen of paper beyond what you see, on every side.
        /// The paper only grows, never shrinks.
        private func growIfNeeded(_ controller: PaperMarkupViewController) {
            // `markup` is our own copy of the paper (PaperMarkup is a value, so
            // reading it gives a copy; `var` lets us change that copy). We
            // change the copy and hand it back below.
            guard !isGrowing, var markup = controller.markup else { return }

            // PaperKit measures the visible area from the paper's top-left
            // corner, so the paper itself is (0, 0, its size) in that same space.
            let visible = controller.contentVisibleFrame
            let paper = CGRect(origin: .zero, size: markup.bounds.size)

            // The area we want covered: what you see, plus one screen on every side.
            let wanted = visible.insetBy(dx: -visible.width, dy: -visible.height)

            // How much paper each side is missing, rounded up to whole steps.
            let left = growth(for: paper.minX - wanted.minX)
            let top = growth(for: paper.minY - wanted.minY)
            let right = growth(for: wanted.maxX - paper.maxX)
            let bottom = growth(for: wanted.maxY - paper.maxY)
            guard left + top + right + bottom > 0 else { return }

            // Never grow in the middle of a pinch. While two fingers are down,
            // or while the zoom springs back from its limit, the scroll view
            // inside PaperKit remembers the paper point under your fingers.
            // Changing the paper then makes the canvas jump. So wait, and
            // check again a moment later.
            if isPinching(controller) {
                growWhenZoomSettles(controller)
                return
            }

            isGrowing = true
            defer { isGrowing = false }  // defer: runs when this function ends, however it ends

            // Make the paper bigger. Growing left or up moves its corner out.
            let old = markup.bounds
            markup.bounds = CGRect(x: old.minX - left,
                                   y: old.minY - top,
                                   width: old.width + left + right,
                                   height: old.height + top + bottom)
            controller.markup = markup  // about 1 ms; undo and selection are kept

            // The corner moved, so everything would jump right/down by the same
            // amount. Move the view along with it, and nothing seems to move.
            // Known cost: if you were flinging toward the left or top edge, the
            // fling stops here. PaperKit has no public way to shift the view
            // without stopping it.
            if left > 0 || top > 0 {
                controller.contentVisibleFrame = visible.offsetBy(dx: left, dy: top)
            }
            background.frame = CGRect(origin: .zero, size: markup.bounds.size)

            // The paper's size is part of the board, so save it too.
            // (We don't know if PaperKit counts our own change as an edit.)
            boardChanged = true
            saveSoon()
        }

        /// Checks for growth once nothing has moved for a moment. Every new
        /// frame cancels the waiting check and starts the wait again. A pinch
        /// that is still going when the wait ends starts it again too.
        private func growWhenZoomSettles(_ controller: PaperMarkupViewController) {
            pendingGrowth?.cancel()
            // weak: if the canvas is gone when the wait ends, do nothing.
            let check = DispatchWorkItem { [weak self, weak controller] in
                guard let self, let controller else { return }
                self.growIfNeeded(controller)
            }
            pendingGrowth = check
            DispatchQueue.main.asyncAfter(deadline: .now() + settleTime, execute: check)
        }

        /// True while two fingers are zooming the canvas (even if they hold
        /// still), and while the zoom springs back after going past its limit.
        /// PaperKit does not tell us this itself, so we ask the scroll view it
        /// keeps inside its view. We look it up fresh each time, because
        /// PaperKit can replace it. If it is ever missing, the answer is
        /// false and the paper grows as before.
        private func isPinching(_ controller: PaperMarkupViewController) -> Bool {
            // compactMap + first: the first subview that is a scroll view, if any.
            let scrollViews = controller.view.subviews.compactMap { $0 as? UIScrollView }
            guard let scrollView = scrollViews.first else { return false }
            return scrollView.isZooming || scrollView.isZoomBouncing
        }

        /// How many points of paper to add for a shortfall: rounded up to whole
        /// growth steps (0 if nothing is missing).
        private func growth(for shortfall: CGFloat) -> CGFloat {
            shortfall > 0 ? (shortfall / growthStep).rounded(.up) * growthStep : 0
        }
    }
}
