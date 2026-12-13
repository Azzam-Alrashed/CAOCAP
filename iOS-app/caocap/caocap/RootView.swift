//
//  RootView.swift
//  caocap
//
//  The first view. It picks the device's role: iPad shows the canvas,
//  iPhone the chat.
//

import SwiftUI

// The one place we check the device type: it picks the device's role.
// Everything inside PadView and PhoneView adapts to window size instead.
struct RootView: View {
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            PadView()
        } else {
            PhoneView()
        }
    }
}

#Preview {
    RootView()
}
