//
//  PaperCanvas.swift
//  caocap
//
//  The canvas: Apple's PaperKit, shown inside SwiftUI.
//

import SwiftUI
import PaperKit
import PencilKit

/// Lets SwiftUI show PaperKit's canvas, which is a UIKit view controller.
struct PaperCanvas: UIViewControllerRepresentable {

    /// Runs once, when the canvas first appears.
    func makeUIViewController(context: Context) -> PaperMarkupViewController {
        // Open the saved board. On first launch there is none, so start a
        // new paper: big (about 14 screens across), and it grows when you
        // get near an edge, so it feels endless. 14,400 = 600 dots of 24 pt.
        let coordinator = context.coordinator
        let markup = coordinator.store.loadBoard()
            ?? PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 14_400, height: 14_400))

        let controller = PaperMarkupViewController(markup: markup, supportedFeatureSet: .latest)
        controller.zoomRange = 0.25...4

        // The dots sit on PaperKit's background layer (contentView),
        // and the coordinator moves them whenever the canvas scrolls or zooms.
        // Only the size: a saved board that grew left or up has a corner
        // below zero, but the dots are always placed from (0, 0).
        coordinator.background.frame = CGRect(origin: .zero, size: markup.bounds.size)
        coordinator.background.addSubview(coordinator.dots)
        controller.contentView = coordinator.background
        controller.delegate = coordinator
        coordinator.startSaving(controller)
        coordinator.pointerProbe.start(controller)  // THROWAWAY TEST

        // Apple's tool palette: our Note button, then Apple's pens, colors,
        // eraser, lasso and undo.
        let toolPicker = PKToolPicker(toolItems: [coordinator.noteTool.item] + PKToolPicker.defaultToolItems)
        toolPicker.addObserver(controller)  // the canvas hears which tool is picked
        coordinator.noteTool.start(controller: controller, toolPicker: toolPicker)
        controller.pencilKitResponderState.activeToolPicker = toolPicker
        controller.pencilKitResponderState.toolPickerVisibility = .visible

        // The palette only shows for the active (first responder) view.
        // The canvas is not on screen yet at this point, so ask one moment
        // later, on the next turn of the main loop.
        DispatchQueue.main.async {
            controller.becomeFirstResponder()
        }
        return controller
    }

    /// Runs when SwiftUI's data changes. Nothing to pass along yet.
    func updateUIViewController(_ controller: PaperMarkupViewController, context: Context) {}

    /// Runs when the canvas goes away. Save what is still waiting, so the
    /// last second of drawing is never lost.
    static func dismantleUIViewController(_ controller: PaperMarkupViewController, coordinator: Coordinator) {
        coordinator.saveNow()
        coordinator.noteTool.stop()
    }

    /// Makes the coordinator, the canvas's listener. It lives in
    /// PaperCanvas+Coordinator.swift.
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
}
