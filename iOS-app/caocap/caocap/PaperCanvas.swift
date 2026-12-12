//
//  PaperCanvas.swift
//  caocap
//
//  The canvas: Apple's PaperKit, shown inside SwiftUI.
//

import SwiftUI
import PaperKit

/// Lets SwiftUI show PaperKit's canvas, which is a UIKit view controller.
struct PaperCanvas: UIViewControllerRepresentable {

    /// Runs once, when the canvas first appears.
    func makeUIViewController(context: Context) -> PaperMarkupViewController {
        // The paper: a large area. Not infinite yet.
        let markup = PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 3000, height: 3000))

        let controller = PaperMarkupViewController(markup: markup, supportedFeatureSet: .latest)
        controller.zoomRange = 0.25...4
        return controller
    }

    /// Runs when SwiftUI's data changes. Nothing to pass along yet.
    func updateUIViewController(_ controller: PaperMarkupViewController, context: Context) {}
}
