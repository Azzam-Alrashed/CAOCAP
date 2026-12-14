import UIKit
import PencilKit
import PaperKit

func plog(_ s: String) { NSLog("PROBE2 %@", s) }
func r(_ f: CGRect) -> String { f.isNull ? "NULL" : String(format: "(%.0f,%.0f %.0fx%.0f)", f.minX, f.minY, f.width, f.height) }

// Our own view, placed inside Apple's palette as the accessory button.
final class Spy: UIButton {
    var onChange: ((String) -> Void)?
    override func layoutSubviews() { super.layoutSubviews(); onChange?("layoutSubviews") }
    override func didMoveToWindow() { super.didMoveToWindow(); onChange?("didMoveToWindow window=\(window.map { String(describing: type(of: $0)) } ?? "nil")") }
    override func didMoveToSuperview() { super.didMoveToSuperview(); onChange?("didMoveToSuperview super=\(superview.map { String(describing: type(of: $0)) } ?? "nil")") }
}

final class VC: UIViewController, PKToolPickerObserver {
    let picker = PKToolPicker()
    let spy = Spy(type: .system)
    let label = UILabel()
    var paper: PaperMarkupViewController!
    var last = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        paper = PaperMarkupViewController(markup: PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 2000, height: 2000)), supportedFeatureSet: .latest)
        addChild(paper); paper.view.frame = view.bounds; paper.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(paper.view); paper.didMove(toParent: self)
        picker.addObserver(paper); picker.addObserver(self)
        spy.setImage(UIImage(systemName: "square.on.circle"), for: .normal)
        spy.backgroundColor = .systemBlue.withAlphaComponent(0.3)
        spy.frame = CGRect(x: 0, y: 0, width: 36, height: 36)
        spy.onChange = { [weak self] why in self?.report("EVENT " + why) }
        spy.addAction(UIAction { [weak self] _ in self?.report("TAPPED") }, for: .touchUpInside)
        picker.accessoryItem = UIBarButtonItem(customView: spy)
        paper.pencilKitResponderState.activeToolPicker = picker
        paper.pencilKitResponderState.toolPickerVisibility = .visible
        label.numberOfLines = 0; label.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        label.frame = CGRect(x: 200, y: 300, width: 450, height: 200); label.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.6)
        label.isUserInteractionEnabled = false
        view.addSubview(label)
        plog("START accessory customView set=\(picker.accessoryItem?.customView === spy)")
        let t = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in self?.report("poll") }
        RunLoop.main.add(t, forMode: .common)
    }
    override func viewDidAppear(_ a: Bool) { super.viewDidAppear(a); _ = paper.becomeFirstResponder() }
    func paletteFrame() -> String {
        var out = "none"
        func walk(_ v: UIView) { if String(describing: type(of: v)) == "PKDrawingPaletteView", !v.isHidden { out = r(v.convert(v.bounds, to: nil)) }; v.subviews.forEach(walk) }
        for s in UIApplication.shared.connectedScenes { (s as? UIWindowScene)?.windows.forEach(walk) }
        return out
    }
    func report(_ why: String) {
        let inWin = spy.window != nil
        let f = inWin ? spy.convert(spy.bounds, to: nil) : .null
        let s = "spyInWindow=\(inWin) spy=\(r(f)) hidden=\(spy.isHidden) alpha=\(spy.alpha) | truth palette=\(paletteFrame()) view=\(r(view.bounds))"
        if s != last || why != "poll" {
            last = s; plog("[\(why)] \(s)")
            label.text = "[\(why)]\n" + s.replacingOccurrences(of: " | ", with: "\n")
        }
    }
    func toolPickerVisibilityDidChange(_ p: PKToolPicker) { report("CB visibility") }
    func toolPickerFramesObscuredDidChange(_ p: PKToolPicker) { report("CB obscured") }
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
