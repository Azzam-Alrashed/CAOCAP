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
//  as adornments. The arrow glides like Cua's agent cursors: each trip is
//  planned once as a gentle curve, slow at both ends, leaning into the
//  move, with a small tap ripple on arrival and a soft float at rest.
//  CoCaptain trails behind on a spring. The pointer parks just off the
//  bottom-right corner of the selection. Reduce Motion: straight, no lean,
//  no ripple, no float. Motion ideas: reports/Cua computer use agents.md.
//
//  Test hooks, from the launch environment (simulator only):
//    PROBE_MODE=jump – set the spot once per selection instead of springs.
//    PROBE_ZOOM=0.35 – zoom out slowly and back, logging the gap.
//    PROBE_EDGE=1    – scroll to the top-left edge so the paper grows.
//    PROBE_TOUR=1    – glide around four spots on screen, every 2 s.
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

    /// CoCaptain's speed, for his spring (canvas points per second).
    var astronautVelocity: CGVector = .zero

    /// One trip of the arrow, planned when it sets off (the Cua way): where
    /// it started, when, how long it takes, and how far the path bows out
    /// to the side, in SCREEN points (signed). The end is read live from
    /// `target`, so zooming mid-trip still lands on the right spot.
    struct Glide {
        var start: CGPoint
        var startTime: CFTimeInterval
        var duration: CFTimeInterval
        var bend: CGFloat
    }
    var glide: Glide?
    /// When the arrow last landed: the float fades back in from here.
    var landedAt: CFTimeInterval = 0
    /// How far the arrow leans into the move, in degrees (0 = upright).
    var lean: CGFloat = 0
    /// The tap ripple on arrival: when it started and where (board coordinates).
    var rippleStart: CFTimeInterval?
    var rippleSpot: CGPoint = .zero
    let rippleID = UUID()
    var reduceMotion: Bool { UIAccessibility.isReduceMotionEnabled }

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

    /// Arrow pictures, one per whole degree of lean, drawn once each.
    var arrowImages: [Int: UIImage] = [:]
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
            // Test hook: PROBE_TOUR=1 sends the arrow around four spots on
            // screen, one every 2 s, to watch the glide without selecting.
            if ProcessInfo.processInfo.environment["PROBE_TOUR"] != nil {
                for i in 0..<8 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2 + Double(i) * 2) { [weak self] in
                        guard let self, let controller = self.controller else { return }
                        let v = controller.contentVisibleFrame
                        let o = controller.markup?.bounds.origin ?? .zero
                        let spots: [(CGFloat, CGFloat)] = [(0.25, 0.25), (0.75, 0.3), (0.7, 0.7), (0.3, 0.65)]
                        let (fx, fy) = spots[i % 4]
                        self.targetBox = nil
                        self.target = CGPoint(x: v.minX + v.width * fx + o.x, y: v.minY + v.height * fy + o.y)
                        self.planGlide()
                        print("PROBE tour \(i) dur=\(self.glide?.duration ?? -1)")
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
        planGlide()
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
                target = parkingSpot(for: box)
                planGlide()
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

        // The arrow: follow the planned trip, or sit on the target.
        moveAlongGlide(now: now)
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

    /// Plans a trip from where the arrow is now to `target`, like Cua's
    /// cursor: longer trips take longer (0.6 to 1 second), and the path
    /// bows gently upward instead of running straight.
    func planGlide() {
        guard !jumpMode else { return }
        // Distance in SCREEN points, so timing feels the same at any zoom.
        let dx = (target.x - arrow.x) * zoom
        let dy = (target.y - arrow.y) * zoom
        let distance = hypot(dx, dy)
        guard distance > 1 else { return }
        let duration = min(1.0, max(0.6, 0.45 + Double(distance) / 1600))
        // Bow out by a quarter of the distance, at most 60 pt. The sign
        // makes sideways trips arc upward, like a relaxed hand.
        var bend = min(60, distance * 0.25)
        if dx > 0 { bend = -bend }
        if reduceMotion { bend = 0 }
        glide = Glide(start: arrow, startTime: CACurrentMediaTime(), duration: duration, bend: bend)
    }

    /// Moves the arrow one frame along its trip: a curve from start to
    /// target, slow at both ends and fast in the middle, leaning into the
    /// move and upright again on landing. Landing starts the tap ripple.
    func moveAlongGlide(now: CFTimeInterval) {
        guard let g = glide else {
            arrow = target  // resting: stay on the spot, even while zooming
            return
        }
        let k = min(1, (now - g.startTime) / g.duration)
        // "Smootherstep": eases out of the start and into the end.
        let e = CGFloat(k * k * k * (k * (k * 6 - 15) + 10))
        let dx = target.x - g.start.x, dy = target.y - g.start.y
        let length = max(hypot(dx, dy), 0.001)
        // The curve's pull point: halfway along, pushed out to the side.
        let side = g.bend / zoom
        let pull = CGPoint(x: (g.start.x + target.x) / 2 - dy / length * side,
                           y: (g.start.y + target.y) / 2 + dx / length * side)
        let w = 1 - e
        arrow = CGPoint(x: w * w * g.start.x + 2 * w * e * pull.x + e * e * target.x,
                        y: w * w * g.start.y + 2 * w * e * pull.y + e * e * target.y)
        // Lean up to 15 degrees into sideways travel, most in mid-trip.
        lean = reduceMotion ? 0 : CGFloat(sin(k * .pi)) * 15 * dx / length
        if k >= 1 {
            arrow = target
            glide = nil
            lean = 0
            landedAt = now
            if !reduceMotion {
                rippleStart = now
                rippleSpot = target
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
        // The arrow floats only at rest: none while it travels, then
        // fading back in over 0.6 s after it lands.
        let floatAmount: CGFloat = (glide != nil || reduceMotion) ? 0 : min(1, CGFloat(time - landedAt) / 0.6)
        let arrowFloat = sin(t * 2 * .pi / 2.8) * 1.5 * floatAmount / zoom
        let astroFloatY = sin(t * 2 * .pi / 3.6 + 1.3) * 3 / zoom
        let astroFloatX = cos(t * 2 * .pi / 5.1) * 1.5 / zoom
        // Our spots are in the board's own coordinates, which stay put when
        // the paper grows. PaperKit places adornments measured from the
        // paper's top-left corner instead, and that corner moves out when
        // the paper grows left or up. Convert, or the pointer flies off.
        let corner = controller?.markup?.bounds.origin ?? .zero
        var adornments = [
            MarkupAdornment(id: astronautID,
                            anchor: .canvas(location: CGPoint(x: astronaut.x + astroFloatX - corner.x,
                                                              y: astronaut.y + astroFloatY - corner.y)),
                            imageConfiguration: .image(astronautImage),
                            dragRegion: .fixed),
        ]
        // The tap ripple: a blue ring that grows and fades in 0.45 s.
        if let start = rippleStart {
            let k = CGFloat(time - start) / 0.45
            if k < 1 {
                adornments.append(MarkupAdornment(
                    id: rippleID,
                    anchor: .canvas(location: CGPoint(x: rippleSpot.x - corner.x, y: rippleSpot.y - corner.y)),
                    imageConfiguration: .image(Self.drawRipple(progress: k)),
                    dragRegion: .fixed))
            } else {
                rippleStart = nil
            }
        }
        let degrees = Int(lean.rounded())
        let arrowImage = arrowImages[degrees] ?? Self.drawArrow(leaning: CGFloat(degrees))
        arrowImages[degrees] = arrowImage
        adornments.append(
            MarkupAdornment(id: arrowID,
                            anchor: .canvas(location: CGPoint(x: arrow.x - corner.x,
                                                              y: arrow.y + arrowFloat - corner.y)),
                            // PaperKit places the picture's centre; shift so the tip lands on the spot.
                            imageConfiguration: .image(arrowImage, alignmentAnchor: CGPoint(
                                x: Self.tipInImage.x - Self.arrowSize.width / 2,
                                y: Self.tipInImage.y - Self.arrowSize.height / 2)),
                            dragRegion: .fixed))
        controller?.adornments = adornments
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
    /// Room around the arrow so it can lean 15 degrees either way, turning
    /// on its tip, without being clipped.
    static let tipInImage = CGPoint(x: 10, y: 5)
    static let arrowSize = CGSize(width: 36, height: 36)

    static func drawArrow(leaning degrees: CGFloat = 0) -> UIImage {
        UIGraphicsImageRenderer(size: arrowSize).image { context in
            // Turn the drawing around the tip (the shadow still falls straight down).
            context.cgContext.translateBy(x: tipInImage.x, y: tipInImage.y)
            context.cgContext.rotate(by: degrees * .pi / 180)
            context.cgContext.translateBy(x: -tipInImage.x, y: -tipInImage.y)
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

    /// One frame of the tap ripple: a ring from 2 to 18 pt across,
    /// fading out as it grows. `progress` runs 0 to 1.
    static func drawRipple(progress k: CGFloat) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40)).image { context in
            let radius = 2 + 16 * k
            context.cgContext.setStrokeColor(UIColor.systemBlue.withAlphaComponent(1 - k).cgColor)
            context.cgContext.setLineWidth(2)
            context.cgContext.strokeEllipse(in: CGRect(x: 20 - radius, y: 20 - radius,
                                                       width: radius * 2, height: radius * 2))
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
