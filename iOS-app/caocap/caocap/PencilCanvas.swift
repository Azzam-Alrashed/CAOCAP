//
//  PencilCanvas.swift
//  caocap
//
//  Experiment: the same two nodes and branch as the PaperKit test,
//  but with plain PencilKit for ink and our own nodes on top.
//
//  Three layers, back to front:
//    dots    — the dotted background
//    canvas  — PencilKit: Pencil ink, finger pan and pinch-zoom
//    overlay — our nodes and the branch between them
//

import SwiftUI
import PencilKit

/// Lets SwiftUI show our UIKit canvas view.
struct PencilCanvas: UIViewRepresentable {
    func makeUIView(context: Context) -> PencilCanvasView {
        PencilCanvasView()
    }

    func updateUIView(_ view: PencilCanvasView, context: Context) {}
}

final class PencilCanvasView: UIView, PKCanvasViewDelegate {

    /// How big the drawing area is. Not infinite yet.
    static let worldSize = CGSize(width: 3000, height: 3000)

    private let dots = UIView()               // dotted background, under the ink
    private let canvas = PKCanvasView()       // Pencil ink; finger pans and zooms
    private let overlay = PassthroughView()   // holds the nodes, above the ink
    private let world = UIView()              // inside overlay; moves and zooms with the canvas
    private let branch = CAShapeLayer()       // the line between the nodes
    private let parent = NodeView(text: "(+ 1 2)", center: CGPoint(x: 500, y: 300))
    private let child = NodeView(text: "1", center: CGPoint(x: 500, y: 550))

    init() {
        super.init(frame: .zero)
        clipsToBounds = true

        // Dots: one small dot image, repeated across the whole world.
        Self.pinToOrigin(dots)
        dots.backgroundColor = UIColor(patternImage: Self.dotTile)
        addSubview(dots)

        // Canvas: see-through, so the dots show. Only the Pencil draws.
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.drawingPolicy = .pencilOnly
        canvas.tool = PKInkingTool(.pen, color: .black, width: 3)
        canvas.contentSize = Self.worldSize
        canvas.minimumZoomScale = 0.25
        canvas.maximumZoomScale = 4
        canvas.delegate = self
        addSubview(canvas)

        // Overlay: the nodes and the branch, in their own "world" view.
        addSubview(overlay)
        Self.pinToOrigin(world)
        overlay.addSubview(world)

        branch.strokeColor = UIColor.systemGray.cgColor
        branch.fillColor = nil
        branch.lineWidth = 3
        world.layer.addSublayer(branch)

        for node in [parent, child] {
            world.addSubview(node)
            node.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(dragNode(_:))))
        }
        updateBranch()
    }

    required init?(coder: NSCoder) {
        fatalError("Not used")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        canvas.frame = bounds
        overlay.frame = bounds
        followCanvas()
    }

    // MARK: Keeping the dots and nodes in step with the canvas

    // The canvas is a scroll view: it tells us when it scrolls or zooms.
    func scrollViewDidScroll(_ scrollView: UIScrollView) { followCanvas() }
    func scrollViewDidZoom(_ scrollView: UIScrollView) { followCanvas() }

    /// Moves and scales the dots and the nodes so they match the canvas.
    private func followCanvas() {
        let zoom = canvas.zoomScale
        let offset = canvas.contentOffset
        // Scale by the zoom, then shift by how far the canvas has scrolled.
        let transform = CGAffineTransform(translationX: -offset.x, y: -offset.y)
            .scaledBy(x: zoom, y: zoom)
        dots.transform = transform
        world.transform = transform
    }

    // MARK: Nodes and the branch

    /// Called continuously while a finger drags a node.
    @objc private func dragNode(_ pan: UIPanGestureRecognizer) {
        guard let node = pan.view else { return }
        let move = pan.translation(in: world)
        node.center.x += move.x
        node.center.y += move.y
        pan.setTranslation(.zero, in: world)
        updateBranch()
    }

    /// Draws the branch from the bottom middle of the parent to the top middle of the child.
    private func updateBranch() {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: parent.frame.midX, y: parent.frame.maxY))
        path.addLine(to: CGPoint(x: child.frame.midX, y: child.frame.minY))

        // Change the line instantly, without UIKit's default fade animation.
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        branch.path = path.cgPath
        CATransaction.commit()
    }

    // MARK: Helpers

    /// Makes a world-sized view whose transform works from its top-left corner.
    private static func pinToOrigin(_ view: UIView) {
        view.bounds = CGRect(origin: .zero, size: worldSize)
        view.layer.anchorPoint = .zero
        view.layer.position = .zero
    }

    private static let dotTile = UIGraphicsImageRenderer(size: CGSize(width: 24, height: 24)).image { _ in
        UIColor.systemGray3.setFill()
        UIBezierPath(ovalIn: CGRect(x: 11, y: 11, width: 2, height: 2)).fill()
    }
}

/// A node: a yellow rounded box with text.
final class NodeView: UILabel {
    init(text: String, center: CGPoint) {
        super.init(frame: CGRect(x: center.x - 80, y: center.y - 40, width: 160, height: 80))
        self.text = text
        font = .systemFont(ofSize: 22)
        textAlignment = .center
        textColor = .black
        backgroundColor = UIColor(red: 1, green: 0.85, blue: 0.4, alpha: 1)
        layer.cornerRadius = 16
        layer.masksToBounds = true
        isUserInteractionEnabled = true   // labels ignore touches unless told otherwise
    }

    required init?(coder: NSCoder) {
        fatalError("Not used")
    }
}

/// Lets touches fall through to the canvas below, except on nodes.
final class PassthroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit is NodeView ? hit : nil
    }
}
