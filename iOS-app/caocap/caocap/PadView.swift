//
//  PadView.swift
//  caocap
//
//  The iPad's role: the canvas.
//

import SwiftUI

struct PadView: View {
    var body: some View {
        PencilCanvas()
            .ignoresSafeArea()
    }
}

#Preview {
    PadView()
}
