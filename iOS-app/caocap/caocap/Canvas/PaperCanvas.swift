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
        // The paper starts big (about 14 screens across) and grows when you
        // get near an edge, so it feels endless. 14,400 = 600 dots of 24 pt.
        let markup = PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 14_400, height: 14_400))

        let controller = PaperMarkupViewController(markup: markup, supportedFeatureSet: .latest)
        controller.zoomRange = 0.25...4

        // The dots sit on PaperKit's background layer (contentView),
        // and the coordinator moves them whenever the canvas scrolls or zooms.
        let coordinator = context.coordinator
        coordinator.background.frame = markup.bounds
        coordinator.background.addSubview(coordinator.dots)
        controller.contentView = coordinator.background
        controller.delegate = coordinator

        // Apple's tool palette: pens, colors, eraser, lasso, undo.
        let toolPicker = PKToolPicker()
        toolPicker.addObserver(controller)  // the canvas hears which tool is picked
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

    /// Makes the coordinator, the canvas's listener. It lives in
    /// PaperCanvas+Coordinator.swift.
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
}
