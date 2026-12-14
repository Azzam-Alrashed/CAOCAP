import UIKit
import PencilKit
import PaperKit

// Throwaway test: Note, Shape, Text and Line live inside Apple's own pen palette.
// Pick one of them, then tap the canvas to place it.

enum OurTool: String, CaseIterable {
    case note, shape, text, line
    var id: String { "com.Ficruty.caocap.tool.\(rawValue)" }
    var name: String { rawValue.capitalized }
    var symbol: String {
        switch self {
        case .note: return "note.text"
        case .shape: return "square.on.circle"
        case .text: return "textformat"
        case .line: return "line.diagonal.arrow"
        }
    }
    var color: UIColor {
        switch self {
        case .note: return .systemYellow
        case .shape: return .systemBlue
        case .text: return .label
        case .line: return .label
        }
    }
}

// Draws a tool the way Apple draws its pens: a tall white barrel, tip at the top.
// Each tool looks like the thing it makes. The picture is tall (160 pt) because the
// palette slides tools up when picked; only the top ~70 pt shows.
enum ShapeKind: Int { case rectangle, ellipse, star, polygon, arrow }

func shapePath(_ kind: ShapeKind, in r: CGRect) -> UIBezierPath {
    switch kind {
    case .rectangle: return UIBezierPath(roundedRect: r, cornerRadius: 3)
    case .ellipse: return UIBezierPath(ovalIn: r)
    case .star, .polygon:
        let n = kind == .star ? 10 : 6
        let path = UIBezierPath()
        for i in 0..<n {
            let a = -CGFloat.pi / 2 + CGFloat(i) * 2 * .pi / CGFloat(n)
            let rad = (kind == .star && i % 2 == 1) ? r.width * 0.21 : r.width / 2
            let pt = CGPoint(x: r.midX + rad * cos(a), y: r.midY + rad * sin(a))
            i == 0 ? path.move(to: pt) : path.addLine(to: pt)
        }
        path.close(); return path
    case .arrow:
        let path = UIBezierPath()
        let y1 = r.midY - r.height * 0.18, y2 = r.midY + r.height * 0.18, hx = r.maxX - r.width * 0.4
        path.move(to: CGPoint(x: r.minX, y: y1)); path.addLine(to: CGPoint(x: hx, y: y1))
        path.addLine(to: CGPoint(x: hx, y: r.minY)); path.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        path.addLine(to: CGPoint(x: hx, y: r.maxY)); path.addLine(to: CGPoint(x: hx, y: y2))
        path.addLine(to: CGPoint(x: r.minX, y: y2)); path.close(); return path
    }
}

func toolImage(_ tool: OurTool, color: UIColor, shape: ShapeKind = .rectangle, arrow: Bool = true) -> UIImage {
    let w: CGFloat = [OurTool.note: 56, .shape: 56, .text: 50, .line: 44][tool]!
    let tall = tool == .note || tool == .shape
    let size = CGSize(width: w, height: tall ? 160 : w)
    let ink = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
    return UIGraphicsImageRenderer(size: size).image { ctx in
        let cg = ctx.cgContext
        // A soft shadow under every tool, like Apple's pens.
        func shadowed(_ draw: () -> Void) {
            cg.saveGState(); cg.setShadow(offset: CGSize(width: 0, height: 1), blur: 3, color: UIColor.black.withAlphaComponent(0.18).cgColor)
            draw(); cg.restoreGState()
        }
        switch tool {
        case .note:
            // A pad of sticky notes: the top note, with the pad's edges running down.
            let top = CGRect(x: 4, y: 6, width: w - 8, height: w - 8)
            shadowed { ink.setFill(); UIBezierPath(roundedRect: top, cornerRadius: 4).fill() }
            // Folded corner.
            let fold = UIBezierPath()
            fold.move(to: CGPoint(x: top.maxX - 12, y: top.maxY)); fold.addLine(to: CGPoint(x: top.maxX, y: top.maxY - 12))
            fold.addLine(to: CGPoint(x: top.maxX - 12, y: top.maxY - 12)); fold.close()
            UIColor.black.withAlphaComponent(0.12).setFill(); fold.fill()
            // A few scribbled lines of writing.
            UIColor.black.withAlphaComponent(0.35).setFill()
            for (i, len) in [0.62, 0.48, 0.55].enumerated() {
                UIBezierPath(roundedRect: CGRect(x: top.minX + 7, y: top.minY + 11 + CGFloat(i) * 9, width: (top.width - 14) * len, height: 2.5), cornerRadius: 1.2).fill()
            }
        default:
            let area = CGRect(x: 9, y: 12, width: w - 18, height: w - 18)
            switch tool {
            case .shape:
                let p = shapePath(shape, in: area.insetBy(dx: 2, dy: 2))
                ink.withAlphaComponent(0.18).setFill(); p.fill()
                ink.setStroke(); p.lineWidth = 3; p.lineJoinStyle = .round; p.stroke()
            case .text:
                let font = UIFont.systemFont(ofSize: 24, weight: .semibold)
                let str = NSAttributedString(string: "Aa", attributes: [.font: font, .foregroundColor: ink])
                let sz = str.size()
                str.draw(at: CGPoint(x: w / 2 - sz.width / 2, y: area.midY - sz.height / 2))
                // a text cursor
                ink.setFill(); UIBezierPath(rect: CGRect(x: w / 2 + sz.width / 2 + 1, y: area.midY - 12, width: 1.5, height: 24)).fill()
            case .line:
                let a = CGPoint(x: area.minX, y: area.maxY), b = CGPoint(x: area.maxX, y: area.minY)
                let line = UIBezierPath(); line.move(to: a); line.addLine(to: b)
                ink.setStroke(); line.lineWidth = 3; line.lineCapStyle = .round; line.stroke()
                if arrow {
                    let head = UIBezierPath()
                    head.move(to: CGPoint(x: b.x - 11, y: b.y + 1)); head.addLine(to: b); head.addLine(to: CGPoint(x: b.x - 1, y: b.y + 11))
                    head.lineWidth = 3; head.lineCapStyle = .round; head.lineJoinStyle = .round; head.stroke()
                } else {
                    ink.setFill(); UIBezierPath(ovalIn: CGRect(x: b.x - 3, y: b.y - 3, width: 6, height: 6)).fill()
                }
            default: break
            }
        }
    }
}

// Options shown when you tap a selected tool again (above Apple's own width/color controls).
final class OptionsVC: UIViewController {
    let titles: [String]
    let current: Int
    let pick: (Int) -> Void
    init(titles: [String], current: Int, pick: @escaping (Int) -> Void) {
        self.titles = titles; self.current = current; self.pick = pick
        super.init(nibName: nil, bundle: nil)
        preferredContentSize = CGSize(width: 260, height: 52)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        let seg = UISegmentedControl(items: titles)
        seg.selectedSegmentIndex = current
        seg.addAction(UIAction { [weak self, weak seg] _ in self?.pick(seg?.selectedSegmentIndex ?? 0) }, for: .valueChanged)
        seg.frame = CGRect(x: 12, y: 10, width: 236, height: 32)
        view.addSubview(seg)
    }
}

final class VC: UIViewController, PKToolPickerObserver {
    var paper: PaperMarkupViewController!
    var picker: PKToolPicker!
    var items: [OurTool: PKToolPickerCustomItem] = [:]
    let shapeKinds: [(String, ShapeConfiguration.Shape)] = [("▢", .rectangle), ("◯", .ellipse), ("★", .star), ("⬡", .regularPolygon), ("➜", .arrowShape)]
    var shapeKind = 0
    var lineArrow = 1

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        paper = PaperMarkupViewController(markup: PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 2000, height: 2000)), supportedFeatureSet: .latest)
        addChild(paper); paper.view.frame = view.bounds; paper.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(paper.view); paper.didMove(toParent: self)

        var ours: [PKToolPickerItem] = []
        for tool in OurTool.allCases {
            var cfg = PKToolPickerCustomItem.Configuration(identifier: tool.id, name: tool.name)
            cfg.defaultColor = tool.color
            cfg.allowsColorSelection = true
            cfg.imageProvider = { [weak self] item in toolImage(tool, color: item.color, shape: ShapeKind(rawValue: self?.shapeKind ?? 0) ?? .rectangle, arrow: (self?.lineArrow ?? 1) == 1) }
            if tool == .shape {
                cfg.viewControllerProvider = { [weak self] _ in
                    OptionsVC(titles: self?.shapeKinds.map(\.0) ?? [], current: self?.shapeKind ?? 0) { self?.shapeKind = $0; self?.items[.shape]?.reloadImage() }
                }
            }
            if tool == .line {
                cfg.viewControllerProvider = { [weak self] _ in
                    OptionsVC(titles: ["Plain", "Arrow"], current: self?.lineArrow ?? 1) { self?.lineArrow = $0; self?.items[.line]?.reloadImage() }
                }
            }
            let item = PKToolPickerCustomItem(configuration: cfg)
            items[tool] = item
            ours.append(item)
        }
        picker = PKToolPicker(toolItems: ours + PKToolPicker.defaultToolItems)
        // Never start on one of our tools (the palette remembers the last pick between launches).
        let firstPen = picker.toolItems.first { item in !OurTool.allCases.contains { $0.id == item.identifier } }
        if OurTool.allCases.contains(where: { $0.id == picker.selectedToolItemIdentifier }), let pen = firstPen {
            picker.selectedToolItemIdentifier = pen.identifier
        }
        picker.addObserver(paper)
        picker.addObserver(self)
        paper.pencilKitResponderState.activeToolPicker = picker
        paper.pencilKitResponderState.toolPickerVisibility = .visible

        lastToolID = picker.selectedToolItemIdentifier
    }

    override func viewDidAppear(_ a: Bool) {
        super.viewDidAppear(a); _ = paper.becomeFirstResponder()
        // Keep looking for our tools in Apple's palette (it can rebuild its views at any time).
        Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in self?.catchOurTaps() }
    }
    // Workaround: Apple's palette always "picks" a tool when tapped, which makes the pen jump.
    // So on our four tools we switch off Apple's own tap handling and listen ourselves.
    // We find them by the name Apple shows to VoiceOver (Note, Shape, Text, Line).
    var hooked = Set<ObjectIdentifier>()
    func catchOurTaps() {
        guard let windows = view.window?.windowScene?.windows else { return }
        func walk(_ v: UIView) {
            if let label = v.accessibilityLabel, let tool = OurTool.allCases.first(where: { $0.name == label }),
               String(describing: type(of: v)).hasPrefix("PKPalette"), !hooked.contains(ObjectIdentifier(v)) {
                hooked.insert(ObjectIdentifier(v))
                v.gestureRecognizers?.forEach { $0.isEnabled = false }   // Apple's tap = "pick this tool"
                let tap = UITapGestureRecognizer(target: self, action: #selector(ourToolTapped(_:)))
                tap.name = tool.id
                v.addGestureRecognizer(tap)
                return
            }
            v.subviews.forEach(walk)
        }
        windows.forEach(walk)
    }

    @objc func ourToolTapped(_ g: UITapGestureRecognizer) {
        guard let v = g.view, let tool = OurTool.allCases.first(where: { $0.id == g.name }) else { return }
        // Rise and fall back, like a quick lift of the ruler.
        UIView.animate(withDuration: 0.15, delay: 0, options: .curveEaseOut) {
            v.transform = CGAffineTransform(translationX: 0, y: -14)
        } completion: { _ in
            UIView.animate(withDuration: 0.35, delay: 0.05, usingSpringWithDamping: 0.6, initialSpringVelocity: 0) { v.transform = .identity }
        }
        insert(tool)
    }

    // Debug: print the palette's views so we can find our tools' buttons.
    func dumpPalette() {
        func walk(_ v: UIView, _ d: Int) {
            let f = v.convert(v.bounds, to: nil)
            if f.minY > 900 || d < 3 {
                NSLog("PAL %@%@ %@ ax=%@ ui=%d gr=%d", String(repeating: " ", count: d), String(describing: type(of: v)), NSCoder.string(for: f), v.accessibilityLabel ?? "-", v.isUserInteractionEnabled ? 1 : 0, v.gestureRecognizers?.count ?? 0)
            }
            v.subviews.forEach { walk($0, d + 1) }
        }
        for w in view.window?.windowScene?.windows ?? [] { NSLog("PAL WINDOW %@", String(describing: type(of: w))); walk(w, 0) }
    }

    // Like the ruler: tapping one of our tools makes it rise, drops one real PaperKit
    // object on the canvas, then the tool falls back and the pen you had is picked again.
    let editMenu = MarkupEditViewController(supportedFeatureSet: .latest) // only passed along; never shown
    var lastToolID: String?

    func toolPickerSelectedToolItemDidChange(_ toolPicker: PKToolPicker) {
        let id = toolPicker.selectedToolItemIdentifier
        guard let tool = OurTool.allCases.first(where: { $0.id == id }) else { lastToolID = id; return }
        // Hand the pick straight back to the pen, in the same moment, so the pen never drops.
        if let back = lastToolID { toolPicker.selectedToolItemIdentifier = back }
        insert(tool)
    }

    // Ask PaperKit itself to insert: it picks the spot and the default look, same as its own + menu.
    func insert(_ tool: OurTool) {
        switch tool {
        case .note:
            // PaperKit has no sticky note, so we hand it one ready-made object: a filled square.
            var one = PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 180, height: 180))
            one.insertNewShape(configuration: ShapeConfiguration(type: .roundedRectangle, fillColor: items[.note]!.color.cgColor), frame: one.bounds)
            paper.markupEditViewController(editMenu, insertNewContents: one)
        case .shape:
            paper.markupEditViewController(editMenu, insertNewShape: shapeKinds[shapeKind].1)
        case .text:
            paper.markupEditViewControllerInsertNewTextbox(editMenu)
        case .line:
            paper.markupEditViewController(editMenu, insertNewLineWithStartMarker: false, endMarker: lineArrow == 1)
        }
    }
}

@main final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ a: UIApplication, configurationForConnecting s: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let c = UISceneConfiguration(name: nil, sessionRole: s.role); c.delegateClass = SceneDelegate.self; return c
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let ws = scene as? UIWindowScene else { return }
        window = UIWindow(windowScene: ws); window?.rootViewController = VC(); window?.makeKeyAndVisible()
    }
}
