import UIKit
import PencilKit
import PaperKit

// Throwaway test: our creation bar dressed like Apple's pen palette.
// Only one bar is on screen at a time; a button on each one switches to the other.

final class AppleStyleBar: UIView {
    let shadowHost = UIView()
    let body = UIView()
    var toolButtons: [UIButton] = []
    var selected = 0
    var onDraw: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        // Soft shadow like Apple's palette.
        shadowHost.layer.shadowColor = UIColor.black.cgColor
        shadowHost.layer.shadowOpacity = 0.12
        shadowHost.layer.shadowRadius = 18
        shadowHost.layer.shadowOffset = CGSize(width: 0, height: 4)
        addSubview(shadowHost)
        body.backgroundColor = .systemBackground
        body.layer.cornerCurve = .continuous
        body.clipsToBounds = true
        shadowHost.addSubview(body)

        // Grab handle at the top.
        let grabber = UIView()
        grabber.backgroundColor = .systemGray4
        grabber.layer.cornerRadius = 2.5
        grabber.tag = 1
        body.addSubview(grabber)

        // Undo / redo, the same grey circles Apple uses.
        for (i, name) in ["arrow.uturn.backward", "arrow.uturn.forward"].enumerated() {
            body.addSubview(circleButton(name, tag: 10 + i, tint: .systemGray2))
        }

        // Our tools, drawn big and dark like Apple's pens. The chosen one rises.
        for (i, name) in ["note.text", "square.on.circle", "character.textbox", "line.diagonal.arrow"].enumerated() {
            let b = UIButton(type: .system)
            b.setImage(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(pointSize: 30, weight: .regular)), for: .normal)
            b.tintColor = .label
            b.tag = 20 + i
            b.addAction(UIAction { [weak self] _ in self?.select(i) }, for: .touchUpInside)
            body.addSubview(b)
            toolButtons.append(b)
        }

        // Colors, like Apple's swatches.
        for (i, c) in [UIColor.systemYellow, .systemPink, .systemTeal, .systemPurple].enumerated() {
            let s = UIView()
            s.backgroundColor = c
            s.tag = 40 + i
            body.addSubview(s)
        }

        // The switch: a grey circle like Apple's "…" button, with a pen in it.
        let draw = circleButton("pencil.tip", tag: 30, tint: .label)
        draw.addAction(UIAction { [weak self] _ in self?.onDraw?() }, for: .touchUpInside)
        body.addSubview(draw)
        select(0, animated: false)
    }
    required init?(coder: NSCoder) { fatalError() }

    func circleButton(_ name: String, tag: Int, tint: UIColor) -> UIButton {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(pointSize: 17, weight: .semibold)), for: .normal)
        b.tintColor = tint
        b.backgroundColor = .systemGray5
        b.tag = tag
        return b
    }

    func select(_ i: Int, animated: Bool = true) {
        selected = i
        let change = { self.setNeedsLayout(); self.layoutIfNeeded() }
        if animated {
            UIView.animate(withDuration: 0.35, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0, animations: change)
        } else { change() }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        shadowHost.frame = bounds
        body.frame = bounds
        body.layer.cornerRadius = bounds.height / 2
        shadowHost.layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: bounds.height / 2).cgPath
        let h = bounds.height, w = bounds.width, mid = h / 2 + 4
        body.viewWithTag(1)?.frame = CGRect(x: w / 2 - 18, y: 7, width: 36, height: 5)
        for i in 0..<2 {
            let b = body.viewWithTag(10 + i)!
            b.frame = CGRect(x: 24 + CGFloat(i) * 45, y: mid - 17, width: 34, height: 34)
            b.layer.cornerRadius = 17
        }
        for (i, b) in toolButtons.enumerated() {
            let lift: CGFloat = i == selected ? -10 : 0
            b.frame = CGRect(x: 160 + CGFloat(i) * 70, y: mid - 26 + lift, width: 52, height: 52)
        }
        for i in 0..<4 {
            let s = body.viewWithTag(40 + i)!
            s.frame = CGRect(x: w - 260 + CGFloat(i % 2) * 45, y: mid - 38 + CGFloat(i / 2) * 44, width: 32, height: 32)
            s.layer.cornerRadius = 16
        }
        let d = body.viewWithTag(30)!
        d.frame = CGRect(x: w - 70, y: mid - 22, width: 44, height: 44)
        d.layer.cornerRadius = 22
    }
}

final class VC: UIViewController {
    let picker = PKToolPicker()
    let bar = AppleStyleBar()
    var paper: PaperMarkupViewController!
    var showingApple = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        paper = PaperMarkupViewController(markup: PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 2000, height: 2000)), supportedFeatureSet: .latest)
        addChild(paper); paper.view.frame = view.bounds; paper.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(paper.view); paper.didMove(toParent: self)
        picker.addObserver(paper)

        // Our one button on Apple's palette: back to our tools.
        picker.accessoryItem = UIBarButtonItem(image: UIImage(systemName: "square.on.circle"), primaryAction: UIAction { [weak self] _ in self?.show(apple: false) })
        paper.pencilKitResponderState.activeToolPicker = picker
        paper.pencilKitResponderState.toolPickerVisibility = .hidden

        bar.onDraw = { [weak self] in self?.show(apple: true) }
        view.addSubview(bar)
    }

    override func viewDidAppear(_ a: Bool) { super.viewDidAppear(a); _ = paper.becomeFirstResponder() }

    // Same size and place as Apple's palette at the bottom edge.
    func barFrame() -> CGRect {
        let m: CGFloat = 20, h: CGFloat = 113.5
        let w = min(view.bounds.width - 80, 740)
        return CGRect(x: view.bounds.midX - w / 2, y: view.bounds.maxY - m - h, width: w, height: h)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let f = barFrame()
        bar.bounds = CGRect(origin: .zero, size: f.size)
        bar.center = CGPoint(x: f.midX, y: f.midY)
    }

    func show(apple: Bool) {
        guard apple != showingApple else { return }
        showingApple = apple
        let away = CGAffineTransform(translationX: 0, y: 200)
        if apple {
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseIn) { self.bar.transform = away } completion: { _ in
                self.paper.pencilKitResponderState.toolPickerVisibility = .visible
            }
        } else {
            paper.pencilKitResponderState.toolPickerVisibility = .hidden
            UIView.animate(withDuration: 0.45, delay: 0.1, usingSpringWithDamping: 0.85, initialSpringVelocity: 0) { self.bar.transform = .identity }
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
