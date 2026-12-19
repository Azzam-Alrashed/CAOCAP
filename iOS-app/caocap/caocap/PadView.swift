//
//  PadView.swift
//  caocap
//
//  The iPad's role: the canvas.
//

import SwiftUI

struct PadView: View {
    @State private var link = PadLink()

    var body: some View {
        PaperCanvas()
            .ignoresSafeArea()  // reach under the status bar and home indicator
            .overlay(alignment: .top) { linkStatus }
            .task { link.start() }  // start looking for the Mac right away
    }

    /// Temporary: a small label showing whether a Mac was found.
    private var linkStatus: some View {
        Text(statusText)
            .font(.footnote)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.thinMaterial, in: Capsule())
            .padding(.top, 8)
            .environment(\.layoutDirection, .rightToLeft)
    }

    private var statusText: String {
        if let failure = link.failure { return "خطأ: \(failure)" }
        if let name = link.macNames.first { return "وجدت الماك: \(name)" }
        return "أبحث عن الماك…"
    }
}

#Preview {
    PadView()
}
