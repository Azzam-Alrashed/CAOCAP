import UIKit
import PencilKit
import PaperKit

func plog(_ s: String) {
    NSLog("PROBE %@", s)
    let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("probe.log")
    let line = s + "\n"
    if let h = try? FileHandle(forWritingTo: url) { h.seekToEndOfFile(); h.write(line.data(using: .utf8)!); try? h.close() }
    else { try? line.write(to: url, atomically: true, encoding: .utf8) }
}
func r(_ f: CGRect) -> String { f.isNull ? "NULL" : String(format: "(%.0f,%.0f %.0fx%.0f)", f.minX, f.minY, f.width, f.height) }

final class VC: UIViewController, PKToolPickerObserver {
    let picker: PKToolPicker = {
        guard ProcessInfo.processInfo.arguments.contains("-custom") else { return PKToolPicker() }
        var cfg = PKToolPickerCustomItem.Configuration(identifier: "dev.probe.node", name: "Node")
        cfg.imageProvider = { item in
            let size = CGSize(width: 40, height: 150)
            return UIGraphicsImageRenderer(size: size).image { ctx in
                UIColor.systemBlue.setFill(); UIBezierPath(roundedRect: CGRect(x: 4, y: 0, width: 32, height: 150), cornerRadius: 8).fill()
            }
        }
        let custom = PKToolPickerCustomItem(configuration: cfg)
        let p = PKToolPicker(toolItems: PKToolPicker.defaultToolItems + [custom])
        p.accessoryItem = UIBarButtonItem(systemItem: .add)
        return p
    }()
    let label = UILabel()
    var host: UIResponder!
    var last = ""
    var cbCount = 0
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let usePaper = !ProcessInfo.processInfo.arguments.contains("-canvas")
        if usePaper {
            let p = PaperMarkupViewController(markup: PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 2000, height: 2000)), supportedFeatureSet: .latest)
            addChild(p); p.view.frame = view.bounds; p.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.addSubview(p.view); p.didMove(toParent: self)
            host = p
            picker.addObserver(p)
        } else {
            let c = PKCanvasView(frame: view.bounds); c.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            c.drawingPolicy = .anyInput
            view.addSubview(c); host = c
            picker.addObserver(c)
        }
        picker.addObserver(self)
        if ProcessInfo.processInfo.arguments.contains("-noautosave") { picker.stateAutosaveName = nil }
        host.pencilKitResponderState.activeToolPicker = picker
        host.pencilKitResponderState.toolPickerVisibility = .visible
        label.numberOfLines = 0; label.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        label.frame = CGRect(x: 250, y: 300, width: 560, height: 260); label.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.6)
        label.isUserInteractionEnabled = false
        view.addSubview(label)
        plog("START mode=\(usePaper ? "paper" : "canvas") args=\(ProcessInfo.processInfo.arguments.dropFirst())")
        if ProcessInfo.processInfo.arguments.contains("-hidetest") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) { plog("SET hidden"); self.host.pencilKitResponderState.toolPickerVisibility = .hidden }
            DispatchQueue.main.asyncAfter(deadline: .now() + 8) { plog("SET visible"); self.host.pencilKitResponderState.toolPickerVisibility = .visible }
            DispatchQueue.main.asyncAfter(deadline: .now() + 11) { plog("SET inactive"); self.host.pencilKitResponderState.toolPickerVisibility = .inactive }
            DispatchQueue.main.asyncAfter(deadline: .now() + 14) { plog("SET visible"); self.host.pencilKitResponderState.toolPickerVisibility = .visible }
        }
        plog("toolItems=\(picker.toolItems.map(\.identifier)) autosave=\(picker.stateAutosaveName ?? "nil")")
        let t = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in self?.poll("poll") }
        RunLoop.main.add(t, forMode: .common)
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        _ = host.becomeFirstResponder()
        plog("becomeFirstResponder isFirst=\(host.isFirstResponder)")
    }
    func paletteViews() -> String {
        var out: [String] = []
        func walk(_ v: UIView, _ depth: Int) {
            let n = String(describing: type(of: v))
            if n.contains("Palette") && !v.isHidden && v.alpha > 0 && v.bounds.width > 0 {
                if out.count < 4 { out.append("\(n)\(r(v.convert(v.bounds, to: nil)))") }
                if n.contains("PaletteView") || n.contains("PKPaletteContainerView") == false { }
            }
            for s in v.subviews { walk(s, depth + 1) }
        }
        for s in UIApplication.shared.connectedScenes { if let ws = s as? UIWindowScene { for w in ws.windows { out.append("W:\(type(of: w))"); walk(w, 0) } } }
        return out.joined(separator: " ")
    }
    func poll(_ why: String) {
        let hc = traitCollection.horizontalSizeClass == .regular ? "R" : "C"
        let dir = traitCollection.layoutDirection == .rightToLeft ? "RTL" : "LTR"
        let s = "obscured=\(r(picker.frameObscured(in: view))) visible=\(picker.isVisible) view=\(r(view.bounds)) safe=\(view.safeAreaInsets.top),\(view.safeAreaInsets.left),\(view.safeAreaInsets.bottom),\(view.safeAreaInsets.right) h=\(hc) \(dir) | \(paletteViews())"
        if s != last || why != "poll" {
            last = s
            plog("[\(why)] cb#\(cbCount) \(s)")
            label.text = "[\(why)] cb#\(cbCount)\n" + s.replacingOccurrences(of: " | ", with: "\n").replacingOccurrences(of: " W:", with: "\nW:")
        }
    }
    func toolPickerFramesObscuredDidChange(_ toolPicker: PKToolPicker) { cbCount += 1; poll("CB framesObscuredDidChange") }
    func toolPickerVisibilityDidChange(_ toolPicker: PKToolPicker) { cbCount += 1; poll("CB visibilityDidChange") }
    func toolPickerSelectedToolItemDidChange(_ toolPicker: PKToolPicker) { cbCount += 1; poll("CB selectedToolItemDidChange \(toolPicker.selectedToolItemIdentifier)") }
    func toolPickerIsRulerActiveDidChange(_ toolPicker: PKToolPicker) { cbCount += 1; poll("CB isRulerActiveDidChange") }
}

@main final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool { true }
    func application(_ application: UIApplication, configurationForConnecting s: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let c = UISceneConfiguration(name: nil, sessionRole: s.role); c.delegateClass = SceneDelegate.self; return c
    }
}
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let ws = scene as? UIWindowScene else { return }
        window = UIWindow(windowScene: ws)
        window?.rootViewController = VC()
        window?.makeKeyAndVisible()
    }
}
