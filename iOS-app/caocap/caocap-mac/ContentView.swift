//
//  ContentView.swift
//  caocap-mac
//
//  The Mac window: for now it only shows whether the iPad can find this Mac.
//

import SwiftUI

struct ContentView: View {
    @State private var link = MacLink()

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.largeTitle)
                .foregroundStyle(.tint)
            Text(statusText)
        }
        .padding(40)
        .environment(\.layoutDirection, .rightToLeft)
        .task { link.start() }  // start as soon as the window appears
    }

    private var statusText: String {
        switch link.status {
        case .starting: "يبدأ…"
        case .advertising: "الآيباد يستطيع رؤية هذا الماك"
        case .failed(let message): "خطأ: \(message)"
        }
    }
}

#Preview {
    ContentView()
}
