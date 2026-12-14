import UIKit
import PencilKit
import PaperKit

// Throwaway test: our creation bar steps out of the way of Apple's pen palette.
// We learn where the palette is from our own button placed inside it.

func plog(_ s: String) { NSLog("PROBE3 %@", s) }

enum Edge: String { case bottom, left, right, top }
enum PaletteState: Equatable { case docked(Edge), moving, minimized, unknown }

final class Spy: UIButton {
    var onChange: (() -> Void)?
    override func layoutSubviews() { super.layoutSubviews(); onChange?() }
    override func didMoveToWindow() { super.didMoveToWindow(); onChange?() }
}

final class CreationBar: UIView {
    let stack = UIStackView()
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 18
        layer.borderWidth = 0.5
        layer.borderColor = UIColor.separator.cgColor
        stack.distribution = .fillEqually
        stack.spacing = 4
        for (icon, name) in [("note.text", "Note"), ("square", "Shape"), ("textformat", "Text"), ("line.diagonal", "Line")] {
            var c = UIButton.Configuration.plain()
            c.image = UIImage(systemName: icon)
            c.title = name
            c.imagePlacement = .top
            c.imagePadding = 4
            c.buttonSize = .mini
            c.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in var a = a; a.font = .systemFont(ofSize: 11); return a }
            c.titleLineBreakMode = .byClipping
            stack.addArrangedSubview(UIButton(configuration: c))
        }
        addSubview(stack)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layoutSubviews() { super.layoutSubviews(); stack.frame = bounds.insetBy(dx: 8, dy: 8) }
}

final class VC: UIViewController {
    let picker = PKToolPicker()
    let spy = Spy(type: .system)
    let bar = CreationBar()
    let status = UILabel()
    var paper: PaperMarkupViewController!
    var barEdge: Edge = .bottom
    var lastState: PaletteState = .unknown

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        paper = PaperMarkupViewController(markup: PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 2000, height: 2000)), supportedFeatureSet: .latest)
        addChild(paper); paper.view.frame = view.bounds; paper.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(paper.view); paper.didMove(toParent: self)
        picker.addObserver(paper)

        spy.setImage(UIImage(systemName: "square.on.circle"), for: .normal)
        spy.frame = CGRect(x: 0, y: 0, width: 36, height: 36)
        spy.onChange = { [weak self] in self?.update() }
        picker.accessoryItem = UIBarButtonItem(customView: spy)
        paper.pencilKitResponderState.activeToolPicker = picker
        paper.pencilKitResponderState.toolPickerVisibility = .visible

        view.addSubview(bar)
        status.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        status.textAlignment = .center
        status.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.6)
        view.addSubview(status)
        for (i, (title, act)) in [("Push up: transform", 1), ("Push up: frame", 2), ("Reset", 0)].enumerated() {
            var c = UIButton.Configuration.filled(); c.title = title; c.buttonSize = .small
            let b = UIButton(configuration: c, primaryAction: UIAction { [weak self] _ in self?.nudge(act) })
            b.tag = 100 + i
            view.addSubview(b)
        }

        let t = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in self?.update() }
        RunLoop.main.add(t, forMode: .common)
    }

    override func viewDidAppear(_ a: Bool) { super.viewDidAppear(a); _ = paper.becomeFirstResponder() }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        status.frame = CGRect(x: view.bounds.midX - 220, y: view.safeAreaInsets.top + 8, width: 440, height: 28)
        for i in 0..<3 { view.viewWithTag(100 + i)?.frame = CGRect(x: view.bounds.midX - 240 + CGFloat(i) * 165, y: view.safeAreaInsets.top + 44, width: 155, height: 34) }
        bar.frame = barFrame(for: barEdge)
        bar.stack.axis = barEdge == .bottom || barEdge == .top ? .horizontal : .vertical
    }

    // Where is Apple's palette? Read it from our button inside it.
    func paletteState() -> PaletteState {
        guard spy.window != nil else { return .unknown }
        let f = spy.convert(spy.bounds, to: nil)
        let b = view.bounds
        if !b.contains(CGPoint(x: f.midX, y: f.midY)) { return .minimized }
        let d: [(Edge, CGFloat)] = [(.left, f.minX), (.right, b.maxX - f.maxX), (.top, f.minY), (.bottom, b.maxY - f.maxY)]
        let nearest = d.min { $0.1 < $1.1 }!
        return nearest.1 > 140 ? .moving : .docked(nearest.0)
    }

    // Our rule: stay at the bottom unless the palette is there; then go left.
    func edgeForBar(_ s: PaletteState) -> Edge? {
        switch s {
        case .docked(.bottom): return .left
        case .docked, .minimized: return .bottom
        case .moving, .unknown: return nil // keep still while the palette is in the air
        }
    }

    func barFrame(for e: Edge) -> CGRect {
        let long: CGFloat = 4 * 60 + 8 * 2 + 12, short: CGFloat = 72, m: CGFloat = 20
        let b = view.bounds.inset(by: view.safeAreaInsets)
        switch e {
        case .bottom: return CGRect(x: b.midX - long / 2, y: b.maxY - m - short, width: long, height: short)
        case .top: return CGRect(x: b.midX - long / 2, y: b.minY + m + 36, width: long, height: short)
        case .left: return CGRect(x: b.minX + m, y: b.midY - long / 2, width: short, height: long)
        case .right: return CGRect(x: b.maxX - m - short, y: b.midY - long / 2, width: short, height: long)
        }
    }

    // The hack: climb from our own button up to Apple's palette view.
    func paletteView() -> UIView? {
        var v = spy.superview
        while let x = v, !String(describing: type(of: x)).contains("DrawingPaletteView") { v = x.superview }
        return v
    }
    var lastPal = ""
    func nudge(_ how: Int) {
        guard let p = paletteView() else { plog("NUDGE no palette view found"); return }
        let w = p.convert(p.bounds, to: nil)
        let dy = view.safeAreaInsets.top + 100 - w.minY
        plog("NUDGE \(how) before window=\(NSCoder.string(for: w)) frame=\(NSCoder.string(for: p.frame)) t=\(p.transform.ty) dy=\(dy)")
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.85, initialSpringVelocity: 0) {
            switch how {
            case 1: p.transform = CGAffineTransform(translationX: 0, y: p.transform.ty + dy)
            case 2: p.frame = p.frame.offsetBy(dx: 0, dy: dy)
            default: p.transform = .identity
            }
        }
    }
    func update() {
        if let p = paletteView() {
            let d = "PAL window=\(NSCoder.string(for: p.convert(p.bounds, to: nil))) frame=\(NSCoder.string(for: p.frame)) ty=\(p.transform.ty)"
            if d != lastPal { lastPal = d; plog(d) }
        }
        let s = paletteState()
        // When the person grabs Apple's palette, give it back its own position.
        if s == .moving, let p = paletteView(), p.transform != .identity {
            p.transform = .identity
            plog("RESET transform because the palette is being dragged")
        }
        guard s != lastState else { return }
        lastState = s
        let name: String
        switch s { case .docked(let e): name = e.rawValue; case .moving: name = "moving"; case .minimized: name = "corner"; case .unknown: name = "?" }
        if let e = edgeForBar(s), e != barEdge {
            barEdge = e
            UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.85, initialSpringVelocity: 0) {
                self.bar.stack.axis = e == .bottom || e == .top ? .horizontal : .vertical
                self.bar.frame = self.barFrame(for: e)
                self.bar.layoutIfNeeded()
            }
        }
        status.text = "palette: \(name)  →  our bar: \(barEdge.rawValue)"
        plog(status.text ?? "")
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
