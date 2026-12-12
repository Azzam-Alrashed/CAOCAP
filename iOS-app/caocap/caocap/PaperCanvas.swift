//
//  PaperCanvas.swift
//  caocap
//
//  Experiment: can PaperKit be CAOCAP's canvas?
//  Two nodes with a branch between them. Move a node,
//  and the branch should follow it.
//

import SwiftUI
import PaperKit

/// Lets SwiftUI show PaperKit's canvas, which is a UIKit view controller.
struct PaperCanvas: UIViewControllerRepresentable {

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    /// Runs once: builds the paper, the nodes, the branch and the canvas.
    func makeUIViewController(context: Context) -> PaperMarkupViewController {
        let coordinator = context.coordinator

        // The paper: a large area. Not infinite yet.
        var markup = PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 3000, height: 3000))

        // Two nodes: rounded rectangles with text inside.
        let parent = Self.makeNode("(+ 1 2)", center: CGPoint(x: 500, y: 300))
        let child = Self.makeNode("1", center: CGPoint(x: 500, y: 550))

        // The branch: a line nobody can select. We move it ourselves.
        let branch = ShapeMarkup(
            shape: .line(start: .zero, end: CGPoint(x: 1, y: 1)),
            frame: .zero,
            strokeColor: UIColor.systemGray.cgColor,
            lineWidth: 3,
            allowedInteractions: .readOnly
        )

        coordinator.parentID = parent.id
        coordinator.childID = child.id
        coordinator.branchID = branch.id

        // Order matters: the branch goes first so it sits under the nodes.
        markup.subelements.append(branch)
        markup.subelements.append(parent)
        markup.subelements.append(child)
        coordinator.reattachBranch(in: &markup)

        // The canvas itself.
        let controller = PaperMarkupViewController(markup: markup, supportedFeatureSet: .latest)
        controller.delegate = coordinator
        controller.contentView = DotGridView(frame: markup.bounds)
        controller.directTouchMode = .selection          // finger: select and move
        controller.indirectPointerTouchMode = .selection // mouse or trackpad: same
        controller.zoomRange = 0.25...4
        return controller
    }

    func updateUIViewController(_ controller: PaperMarkupViewController, context: Context) {}

    /// A node: a rounded rectangle with text, 160 × 80 points.
    static func makeNode(_ text: String, center: CGPoint) -> ShapeMarkup {
        ShapeMarkup(
            shape: .roundedRectangle(cornerRadius: 0.2),
            frame: CGRect(x: center.x - 80, y: center.y - 40, width: 160, height: 80),
            fillColor: CGColor(srgbRed: 1, green: 0.85, blue: 0.4, alpha: 1),
            attributedText: AttributedString(text),
            allowedInteractions: .all.subtracting(.rotate)
        )
    }
}

extension PaperCanvas {

    /// Hears from the canvas and keeps the branch attached to its nodes.
    @MainActor
    final class Coordinator: PaperMarkupViewController.Delegate {
        var parentID = MarkupID<ShapeMarkup>()
        var childID = MarkupID<ShapeMarkup>()
        var branchID = MarkupID<ShapeMarkup>()

        /// Where the branch's ends were last put, so we only move it when a node moved.
        private var lastEnds: (start: CGPoint, end: CGPoint)?

        /// Called by the canvas whenever something changes, for example a node moved.
        func paperMarkupViewControllerDidChangeMarkup(_ controller: PaperMarkupViewController) {
            guard var markup = controller.markup else { return }
            if reattachBranch(in: &markup) {
                // Hand the change back a moment later. Set right away, inside
                // this callback, the canvas keeps the new data but doesn't redraw.
                DispatchQueue.main.async {
                    controller.markup = markup
                }
            }
        }

        /// Puts the branch from the bottom middle of the parent to the top middle of the child.
        /// Returns true if the branch had to move.
        @discardableResult
        func reattachBranch(in markup: inout PaperMarkup) -> Bool {
            guard let parent = markup.subelements[parentID],
                  let child = markup.subelements[childID],
                  var branch = markup.subelements[branchID] else { return false }

            let start = CGPoint(x: parent.frame.midX, y: parent.frame.maxY)
            let end = CGPoint(x: child.frame.midX, y: child.frame.minY)

            // Nothing moved: leave it alone (this also stops endless updates).
            if let last = lastEnds, last.start.isClose(to: start), last.end.isClose(to: end) {
                return false
            }
            lastEnds = (start, end)

            // A line's frame is the box around both ends, at least 1 point wide and tall.
            let box = CGRect(
                x: min(start.x, end.x),
                y: min(start.y, end.y),
                width: max(abs(end.x - start.x), 1),
                height: max(abs(end.y - start.y), 1)
            )

            // Inside that box, PaperKit measures the line's ends from 0 to 1.
            func unit(_ point: CGPoint) -> CGPoint {
                CGPoint(x: (point.x - box.minX) / box.width,
                        y: (point.y - box.minY) / box.height)
            }

            branch.frame = box
            branch.shape = .line(start: unit(start), end: unit(end))
            markup.subelements.updateOrAppend(branch)
            return true
        }
    }
}

/// The dotted background under everything: one dot every 24 points.
final class DotGridView: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        // A small tile with one dot, repeated across the whole view.
        backgroundColor = UIColor(patternImage: Self.dotTile)
    }

    required init?(coder: NSCoder) {
        fatalError("Not used")
    }

    private static let dotTile = UIGraphicsImageRenderer(size: CGSize(width: 24, height: 24)).image { _ in
        UIColor.systemGray3.setFill()
        UIBezierPath(ovalIn: CGRect(x: 11, y: 11, width: 2, height: 2)).fill()
    }
}

private extension CGPoint {
    /// True if the two points are less than half a point apart.
    func isClose(to other: CGPoint) -> Bool {
        abs(x - other.x) < 0.5 && abs(y - other.y) < 0.5
    }
}
