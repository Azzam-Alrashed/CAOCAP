//
//  PadView.swift
//  caocap
//
//  The iPad's role: the canvas.
//

import SwiftUI

struct PadView: View {
    var body: some View {
        PaperCanvas()
            .ignoresSafeArea()  // reach under the status bar and home indicator
    }
}

#Preview {
    PadView()
}
