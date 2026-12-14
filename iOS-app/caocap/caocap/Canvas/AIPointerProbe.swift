//
//  AIPointerProbe.swift
//  caocap
//
//  TEST VERSION of the AI pointer, kept so the work isn't lost. It answers
//  "can PaperKit's adornments carry the AI pointer?" (yes) and is meant to
//  be rebuilt cleanly as the real feature, without the test hooks and logs.
//  Findings: reports/AI pointer on the canvas.md.
//
//  What it does: a blue copy of the iPad pointer and CoCaptain (from v9)
//  as two adornments, moved every frame on springs, with a gentle hover.
//  The pointer parks just off the bottom-right corner of the selection.
//
//  Test hooks, from the launch environment (simulator only):
//    PROBE_MODE=jump – set the spot once per selection instead of springs.
//    PROBE_ZOOM=0.35 – zoom out slowly and back, logging the gap.
//    PROBE_EDGE=1    – scroll to the top-left edge so the paper grows.
//  It also logs the board's items at launch (used to find the
//  duplicate-note bug).
//

import UIKit
import PaperKit
import PencilKit

@MainActor
final class AIPointerProbe {
    let arrowID = UUID()
    let astronautID = UUID()
    weak var controller: PaperMarkupViewController?

    /// Arrow tip and astronaut spot, in the paper's coordinates.
    var arrow: CGPoint = .zero
    var astronaut: CGPoint = .zero
    var target: CGPoint = .zero

    /// The selected object's box, in board coordinates, if any.
    var targetBox: CGRect?

    /// How far the tip parks off the box's bottom-right corner, in SCREEN
    /// points: clear of Apple's resize handle at any zoom. The arrow faces
    /// up-left, so from here it points straight at the corner.
    static let cornerGap: CGFloat = 12

    /// Speeds, for the springs (canvas points per second).
    var arrowVelocity: CGVector = .zero
    var astronautVelocity: CGVector = .zero

    /// CoCaptain's place, measured from the arrow's tip in SCREEN points.
    /// Kept in screen points so zooming never moves him; only the arrow's
    /// own travel makes him lag.
    var astronautOffset = AIPointerProbe.astronautGap
    var previousArrow: CGPoint = .zero
    var lastTick: CFTimeInterval = 0

    /// Where CoCaptain floats, from the arrow's tip, in SCREEN points
    /// (divided by the zoom, so the gap looks the same at any zoom).
    static let astronautGap = CGVector(dx: 40, dy: 50)

    var link: CADisplayLink?
    let jumpMode = ProcessInfo.processInfo.environment["PROBE_MODE"] == "jump"
    var frameCount = 0
    var lastBox: CGRect = .null
    var sampleFramesLeft = 0

    lazy var arrowImage = Self.drawArrow()
    lazy var astronautImage = Self.drawAstronaut()

    func start(_ controller: PaperMarkupViewController) {
        self.controller = controller
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self, let controller = self.controller, let markup = controller.markup else { return }
            let v = controller.contentVisibleFrame
            let origin = markup.bounds.origin
            // Start in the middle of what you see.
            self.arrow = CGPoint(x: v.midX + origin.x, y: v.midY + origin.y)
            self.previousArrow = self.arrow
            self.astronaut = self.arrow
            self.target = self.arrow
            // Duplicate check: how many things are on the board at launch?
            let items = markup.subelements
            print("PROBE board count=\(items.count)")
            for (i, item) in items.enumerated() {
                print("PROBE item \(i): \(String(describing: item).prefix(160))")
            }
            let df = ISO8601DateFormatter()
            for stroke in items.strokes {
                print("PROBE stroke ink=\(stroke.ink.inkType.rawValue) points=\(stroke.path.count) bounds=\(stroke.renderBounds) created=\(df.string(from: stroke.path.creationDate))")
            }
            print("PROBE start mode=\(self.jumpMode ? "jump" : "step") visible=\(v) paperOrigin=\(origin) arrow=\(self.arrow)")
            self.apply()
            self.log("after start")
            // Test hook: PROBE_ZOOM=0.35 zooms out slowly after 2 s, then back in.
            if let z = ProcessInfo.processInfo.environment["PROBE_ZOOM"].flatMap(Double.init) {
                self.zoomTest(to: CGFloat(z))
            }
            // Test hook: PROBE_EDGE=1 scrolls to the top-left edge after 2 s,
            // so the paper grows left and up, then logs where the pointer is.
            if ProcessInfo.processInfo.environment["PROBE_EDGE"] != nil {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                    guard let self, let controller = self.controller else { return }
                    let v = controller.contentVisibleFrame
                    // Keep the pointer in view: put it 200 pt from the top-left.
                    let corner = controller.markup?.bounds.origin ?? .zero
                    self.target = CGPoint(x: 200 + corner.x, y: 200 + corner.y)
                    self.arrow = self.target
                    self.previousArrow = self.arrow
                    controller.contentVisibleFrame = CGRect(x: 0, y: 0, width: v.width, height: v.height)
                    for delay in [0.5, 1.5, 3.0] {
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                            guard let self, let controller = self.controller else { return }
                            print("PROBE edge t=\(delay) paperOrigin=\(controller.markup?.bounds.origin ?? .zero) visible=\(controller.contentVisibleFrame) shown=\(controller.adornmentFrame(for: self.arrowID) ?? .null)")
                        }
                    }
                }
            }
            let link = CADisplayLink(target: Tick(self), selector: #selector(Tick.tick))
            link.add(to: .main, forMode: .common)
            self.link = link
        }
    }

    /// Called by the canvas when the selection changes.
    func selectionChanged() {
        guard let controller else { return }
        let box = controller.selectedMarkup.contentsRenderFrame
        print("PROBE selection count=\(controller.selection.count) box=\(box)")
        guard !controller.selection.isEmpty, !box.isNull, !box.isEmpty else { return }
        // Glide to just off the bottom-right corner of the selection.
        targetBox = box
        target = parkingSpot(for: box)
        if jumpMode {
            arrow = target
            astronaut = CGPoint(x: target.x + Self.astronautGap.dx / zoom, y: target.y + Self.astronautGap.dy / zoom)
            apply()
            sampleFramesLeft = 40  // watch what PaperKit shows for ~0.7 s
        }
    }

    /// Every screen frame.
    func tick() {
        guard let controller else { return }
        frameCount += 1

        // Drag test: does the selection's box move live while dragging?
        if !controller.selection.isEmpty {
            let box = controller.selectedMarkup.contentsRenderFrame
            if box != lastBox {
                print("PROBE live box f=\(frameCount) \(box)")
                lastBox = box
                targetBox = box
            }
        }

        if jumpMode {
            if sampleFramesLeft > 0 {
                sampleFramesLeft -= 1
                log("jump sample")
            }
            return
        }

        // Recomputed every frame, because the gap is in screen points and
        // the zoom can change.
        if let box = targetBox { target = parkingSpot(for: box) }

        // Time since the last frame (capped, so a pause doesn't fling it).
        let now = CACurrentMediaTime()
        let dt = lastTick == 0 ? 1.0 / 60 : min(now - lastTick, 1.0 / 30)
        lastTick = now

        // Weight: the arrow is pulled to its target by a spring, so it starts
        // gently, overshoots a touch and settles.
        spring(&arrow, &arrowVelocity, toward: target, stiffness: 90, damping: 14, dt: dt)
        // CoCaptain: when the arrow travels, he is left behind by the same
        // screen distance, then a softer spring pulls him back to his place
        // beside it. Zooming changes nothing here.
        astronautOffset.dx -= (arrow.x - previousArrow.x) * zoom
        astronautOffset.dy -= (arrow.y - previousArrow.y) * zoom
        previousArrow = arrow
        var offsetPoint = CGPoint(x: astronautOffset.dx, y: astronautOffset.dy)
        spring(&offsetPoint, &astronautVelocity,
               toward: CGPoint(x: Self.astronautGap.dx, y: Self.astronautGap.dy),
               stiffness: 28, damping: 8, dt: dt)
        astronautOffset = CGVector(dx: offsetPoint.x, dy: offsetPoint.y)
        astronaut = CGPoint(x: arrow.x + astronautOffset.dx / zoom,
                            y: arrow.y + astronautOffset.dy / zoom)

        let t0 = CACurrentMediaTime()
        apply(time: now)
        let ms = (CACurrentMediaTime() - t0) * 1000
        if frameCount % 120 == 0 { log(String(format: "step apply=%.2fms", ms)) }
    }

    /// Test hook: zoom out around the pointer in small steps (like a pinch),
    /// hold, then zoom back in.
    func zoomTest(to finalZoom: CGFloat) {
        guard let controller else { return }
        let start = controller.contentVisibleFrame
        let steps = 60
        for i in 0...steps * 2 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2 + Double(i) / 30 + (i > steps ? 1.5 : 0)) { [weak self] in
                guard let self, let controller = self.controller else { return }
                let f = CGFloat(i <= steps ? i : steps * 2 - i) / CGFloat(steps)
                let z = 1 + (finalZoom - 1) * f
                let w = start.width / z, h = start.height / z
                controller.contentVisibleFrame = CGRect(x: start.midX - w / 2, y: start.midY - h / 2, width: w, height: h)
                if i % 10 == 0 { print("PROBE zoomtest i=\(i) zoom=\(self.zoom) arrow=\(self.arrow) astro=\(self.astronaut) shown=\(controller.adornmentFrame(for: self.arrowID) ?? .null) astroShown=\(controller.adornmentFrame(for: self.astronautID) ?? .null)") }
            }
        }
    }

    /// Where the tip parks for a selected box: just off its bottom-right corner.
    func parkingSpot(for box: CGRect) -> CGPoint {
        CGPoint(x: box.maxX + Self.cornerGap / zoom, y: box.maxY + Self.cornerGap / zoom)
    }

    /// The zoom right now (1 = actual size).
    var zoom: CGFloat { max(controller?.scrollConfiguration.zoomScale ?? 1, 0.05) }

    /// One step of a spring: pull toward the target, slowed by damping.
    func spring(_ position: inout CGPoint, _ velocity: inout CGVector, toward target: CGPoint,
                stiffness: CGFloat, damping: CGFloat, dt: CGFloat) {
        let ax = stiffness * (target.x - position.x) - damping * velocity.dx
        let ay = stiffness * (target.y - position.y) - damping * velocity.dy
        velocity.dx += ax * dt
        velocity.dy += ay * dt
        position.x += velocity.dx * dt
        position.y += velocity.dy * dt
    }

    /// Hands both pictures to PaperKit at their current spots, plus a
    /// gentle hover: both float up and down slowly, out of step, as if
    /// weightless. Sizes are in screen points, divided by the zoom.
    func apply(time: CFTimeInterval = CACurrentMediaTime()) {
        let t = CGFloat(time)
        let arrowFloat = sin(t * 2 * .pi / 2.8) * 1.5 / zoom
        let astroFloatY = sin(t * 2 * .pi / 3.6 + 1.3) * 3 / zoom
        let astroFloatX = cos(t * 2 * .pi / 5.1) * 1.5 / zoom
        // Our spots are in the board's own coordinates, which stay put when
        // the paper grows. PaperKit places adornments measured from the
        // paper's top-left corner instead, and that corner moves out when
        // the paper grows left or up. Convert, or the pointer flies off.
        let corner = controller?.markup?.bounds.origin ?? .zero
        controller?.adornments = [
            MarkupAdornment(id: astronautID,
                            anchor: .canvas(location: CGPoint(x: astronaut.x + astroFloatX - corner.x,
                                                              y: astronaut.y + astroFloatY - corner.y)),
                            imageConfiguration: .image(astronautImage),
                            dragRegion: .fixed),
            MarkupAdornment(id: arrowID,
                            anchor: .canvas(location: CGPoint(x: arrow.x - corner.x,
                                                              y: arrow.y + arrowFloat - corner.y)),
                            // PaperKit places the picture's centre; shift so the tip lands on the spot.
                            imageConfiguration: .image(arrowImage, alignmentAnchor: CGPoint(
                                x: Self.tipInImage.x - Self.arrowSize.width / 2,
                                y: Self.tipInImage.y - Self.arrowSize.height / 2)),
                            dragRegion: .fixed),
        ]
    }

    func log(_ what: String) {
        let f = controller?.adornmentFrame(for: arrowID) ?? .null
        print("PROBE \(what) wanted=\(arrow) shownFrame=\(f)")
    }

    // MARK: pictures

    /// The iPad pointer's shape, traced from a screenshot of the real one:
    /// a rounded arrowhead, no stem. Corners in points, tip at (0, 0), each
    /// with its rounding radius.
    static let pointerCorners: [(x: CGFloat, y: CGFloat, radius: CGFloat)] = [
        (0, 0, 0.9),        // tip
        (13.5, 13.5, 1.05), // right
        (5.5, 13.5, 0.5),   // notch
        (0, 19, 1.3),       // bottom
    ]

    /// Where the tip sits inside the picture.
    /// Heavier look: the iPad shape, 25% bigger, with a soft shadow under it.
    static let pointerScale: CGFloat = 1.25
    static let tipInImage = CGPoint(x: 5, y: 4)
    static let arrowSize = CGSize(width: 28, height: 34)

    static func drawArrow() -> UIImage {
        UIGraphicsImageRenderer(size: arrowSize).image { context in
            let corners = pointerCorners.map {
                CGPoint(x: tipInImage.x + $0.x * pointerScale, y: tipInImage.y + $0.y * pointerScale)
            }
            let path = CGMutablePath()
            // Start halfway along the left edge, then round each corner.
            path.move(to: CGPoint(x: corners[0].x, y: (corners[0].y + corners[3].y) / 2))
            for i in 0..<corners.count {
                path.addArc(tangent1End: corners[i],
                            tangent2End: corners[(i + 1) % corners.count],
                            radius: pointerCorners[i].radius * pointerScale)
            }
            path.closeSubpath()
            context.cgContext.addPath(path)
            context.cgContext.setShadow(offset: CGSize(width: 0, height: 1.5), blur: 3,
                                        color: UIColor.black.withAlphaComponent(0.3).cgColor)
            context.cgContext.setFillColor(UIColor.systemBlue.cgColor)
            context.cgContext.fillPath()
        }
    }

    /// The astronaut: CoCaptain from CAOCAP v9, drawn small enough to
    /// keep company without taking attention from the arrow.
    static let astronautSize = CGSize(width: 26, height: 26.5)

    static func drawAstronaut() -> UIImage {
        guard let art = UIImage(named: "CoCaptain") else { return UIImage() }
        return UIGraphicsImageRenderer(size: astronautSize).image { _ in
            art.draw(in: CGRect(origin: .zero, size: astronautSize))
        }
    }
}

/// CADisplayLink keeps a strong hold on its target, so it gets this small helper.
private final class Tick: NSObject {
    weak var probe: AIPointerProbe?
    init(_ probe: AIPointerProbe) { self.probe = probe }
    @objc func tick() { MainActor.assumeIsolated { probe?.tick() } }
}

extension PaperCanvas.Coordinator {
    func paperMarkupViewControllerDidChangeSelection(_ controller: PaperMarkupViewController) {
        pointerProbe.selectionChanged()
    }
}
