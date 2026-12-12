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
        // The paper: a large area. Not infinite yet.
        let markup = PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 3000, height: 3000))

        let controller = PaperMarkupViewController(markup: markup, supportedFeatureSet: .latest)
        controller.zoomRange = 0.25...4

        // Apple's tool palette: pens, colors, eraser, lasso, undo.
        let toolPicker = PKToolPicker()
        toolPicker.addObserver(controller)  // the canvas hears which tool is picked
        controller.pencilKitResponderState.activeToolPicker = toolPicker
        controller.pencilKitResponderState.toolPickerVisibility = .visible

        // The palette only shows for the active (first responder) view.
        // Wait until the canvas is on screen, then make it active.
        DispatchQueue.main.async {
            controller.becomeFirstResponder()
        }
        return controller
    }

    /// Runs when SwiftUI's data changes. Nothing to pass along yet.
    func updateUIViewController(_ controller: PaperMarkupViewController, context: Context) {}
}
