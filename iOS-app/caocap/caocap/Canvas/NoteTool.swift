//
//  NoteTool.swift
//  caocap
//
//  The Note button in Apple's tool palette. A tap drops one sticky note
//  on the board, like a quick lift of the ruler: the pen you had stays
//  picked.
//

import UIKit
import PencilKit
import PaperKit

/// The Note button: its picture in the palette, catching its tap, and
/// adding the note.
@MainActor
final class NoteTool: NSObject, PKToolPickerObserver {

    /// The name Apple shows for the button (and reads out to VoiceOver).
    /// We also use it to find the button in the palette, so the two must match.
    let name = String(localized: "Note")

    /// A sticky note's size: 10 dots of the 24-pt grid across.
    let noteSize = CGSize(width: 240, height: 240)

    /// Freeform-like warm yellow.
    let noteColor = UIColor(red: 1.0, green: 0.878, blue: 0.40, alpha: 1)

    /// The button itself, to put in Apple's palette.
    private(set) lazy var item: PKToolPickerCustomItem = {
        var config = PKToolPickerCustomItem.Configuration(identifier: "com.Ficruty.caocap.tool.note", name: name)
        config.defaultColor = noteColor
        config.allowsColorSelection = false  // one color for now
        config.imageProvider = { [noteColor] _ in Self.icon(color: noteColor) }
        return PKToolPickerCustomItem(configuration: config)
    }()

    private weak var controller: PaperMarkupViewController?
    private weak var toolPicker: PKToolPicker?

    /// The pen picked before our button, so we can hand the pick back.
    private var lastPenID: String?

    /// Looks for our button every 0.3 s (see `catchOurTap`).
    private var finder: Timer?

    /// Buttons we have already taken over, so we don't do it twice.
    private var caught = Set<ObjectIdentifier>()

    /// When the button started, to ignore the palette's own picks while
    /// it sets itself up.
    private var startedAt: CFTimeInterval = 0

    /// How long after starting the palette may still pick tools on its own.
    private let settleTime: CFTimeInterval = 1

    /// PaperKit's insert menu: only passed along when asking PaperKit to
    /// add the note, never shown.
    private lazy var editMenu = MarkupEditViewController(supportedFeatureSet: .latest)

    // MARK: - Starting

    func start(controller: PaperMarkupViewController, toolPicker: PKToolPicker) {
        self.controller = controller
        self.toolPicker = toolPicker
        startedAt = CACurrentMediaTime()
        toolPicker.addObserver(self)

        // The palette remembers the last pick between launches. Never start
        // on our button: start on the first of Apple's pens instead.
        if toolPicker.selectedToolItemIdentifier == item.identifier,
           let pen = toolPicker.toolItems.first(where: { $0.identifier != item.identifier }) {
            toolPicker.selectedToolItemIdentifier = pen.identifier
        }
        lastPenID = toolPicker.selectedToolItemIdentifier

        finder = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.catchOurTap() }
        }
    }

    func stop() {
        finder?.invalidate()
        finder = nil
    }

    // MARK: - Catching the tap (workaround)

    /// Apple's palette always "picks" a tool when tapped, which would make
    /// the pen jump. There is no official way to act like the ruler, so on
    /// our button we switch off Apple's tap handling and listen ourselves.
    /// We find the button by the name Apple gives it for VoiceOver.
    /// Fragile: this relies on how Apple builds its palette inside, so an
    /// iOS update can break it. If it does, the safety net below still
    /// adds the note (the pen just blinks).
    private func catchOurTap() {
        guard let windows = controller?.view.window?.windowScene?.windows else { return }
        func look(in view: UIView) {
            if view.accessibilityLabel == name,
               String(describing: type(of: view)).hasPrefix("PKPalette"),
               !caught.contains(ObjectIdentifier(view)) {
                caught.insert(ObjectIdentifier(view))
                view.gestureRecognizers?.forEach { $0.isEnabled = false }  // Apple's "pick this tool"
                view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped(_:))))
                return
            }
            view.subviews.forEach(look)
        }
        windows.forEach(look)
    }

    @objc private func tapped(_ tap: UITapGestureRecognizer) {
        guard let button = tap.view else { return }
        // Rise and fall back, like a quick lift of the ruler.
        UIView.animate(withDuration: 0.15, delay: 0, options: .curveEaseOut) {
            button.transform = CGAffineTransform(translationX: 0, y: -14)
        } completion: { _ in
            UIView.animate(withDuration: 0.35, delay: 0.05, usingSpringWithDamping: 0.6,
                           initialSpringVelocity: 0) { button.transform = .identity }
        }
        addNote()
    }

    // MARK: - Safety net

    /// If our button gets picked, hand the pick straight back to the pen.
    ///
    /// The palette also picks tools on its own: right after launch it can
    /// switch to our button by itself (seen on the iPad when the last tool
    /// was the lasso). That must not add a note. So the note is only added
    /// here when it can only have been a real tap that the workaround
    /// missed: our tap catcher hasn't caught the button, and the palette
    /// has had time to settle.
    func toolPickerSelectedToolItemDidChange(_ toolPicker: PKToolPicker) {
        let picked = toolPicker.selectedToolItemIdentifier
        guard picked == item.identifier else {
            lastPenID = picked
            return
        }
        if let pen = lastPenID { toolPicker.selectedToolItemIdentifier = pen }

        let settled = CACurrentMediaTime() - startedAt > settleTime
        if caught.isEmpty && settled {
            addNote()
        }
    }

    // MARK: - Adding the note

    /// Adds one sticky note through PaperKit's own insert, the same path as
    /// its + menu. PaperKit picks the spot (near the middle of the screen),
    /// selects the note, and makes it one undo step.
    /// PaperKit has no sticky note, so a note is a filled square that you
    /// can write in.
    private func addNote() {
        guard let controller else { return }
        let frame = CGRect(origin: .zero, size: noteSize)
        // The note keeps its square size, like a paper note: no
        // autoresizing, which made it shrink to the text and jump.
        // An empty text can't carry a style, so the note starts with one
        // invisible character (a zero-width space) that carries it. What you
        // type then takes on that style instead of PaperKit's default.
        let note = ShapeMarkup(shape: .rectangle, frame: frame,
                               fillColor: noteColor.cgColor, strokeColor: nil, lineWidth: 0,
                               attributedText: noteText("\u{200B}"))
        var contents = PaperMarkup(bounds: frame)
        contents.subelements.append(note)
        controller.markupEditViewController(editMenu, insertNewContents: contents)
    }

    /// The note's text style, like Freeform's: bold, centred, near-black.
    /// Natural direction, so Arabic runs right to left.
    private func noteText(_ string: String) -> AttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.baseWritingDirection = .natural
        let text = NSAttributedString(string: string, attributes: [
            .font: UIFont.systemFont(ofSize: 22, weight: .semibold),
            .foregroundColor: UIColor(white: 0.11, alpha: 1),
            .paragraphStyle: paragraph,
        ])
        // Turn UIKit's styled text into the kind PaperKit takes.
        return (try? AttributedString(text, including: \.uiKit)) ?? AttributedString(string)
    }

    // MARK: - The button's picture

    /// A sticky note floating in the palette, with a folded corner and a
    /// few lines of writing. Not flipped in Arabic: it shows a real object.
    static func icon(color: UIColor) -> UIImage {
        let size = CGSize(width: 52, height: 60)
        return UIGraphicsImageRenderer(size: size).image { context in
            let cg = context.cgContext
            let note = CGRect(x: 5, y: 8, width: 42, height: 42)

            // The note, with a soft shadow under it.
            cg.saveGState()
            cg.setShadow(offset: CGSize(width: 0, height: 2), blur: 4,
                         color: UIColor.black.withAlphaComponent(0.22).cgColor)
            color.setFill()
            UIBezierPath(roundedRect: note, cornerRadius: 3).fill()
            cg.restoreGState()

            // Folded bottom corner.
            let fold = UIBezierPath()
            fold.move(to: CGPoint(x: note.maxX - 10, y: note.maxY))
            fold.addLine(to: CGPoint(x: note.maxX, y: note.maxY - 10))
            fold.addLine(to: CGPoint(x: note.maxX - 10, y: note.maxY - 10))
            fold.close()
            UIColor.black.withAlphaComponent(0.12).setFill()
            fold.fill()

            // A few lines of writing.
            UIColor.black.withAlphaComponent(0.3).setFill()
            for (row, length) in [0.7, 0.5, 0.6].enumerated() {
                let line = CGRect(x: note.minX + 7, y: note.minY + 10 + CGFloat(row) * 8,
                                  width: (note.width - 14) * length, height: 2.5)
                UIBezierPath(roundedRect: line, cornerRadius: 1.2).fill()
            }
        }
    }
}
