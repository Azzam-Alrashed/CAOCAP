//
//  ContentView.swift
//  caocap
//
//  Created by Azzam Alrashed on 05/12/2026.
//

import SwiftUI

// The one place we check the device type: it picks the device's role.
// Everything inside PadView and PhoneView adapts to window size instead.
struct ContentView: View {
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            PadView()
        } else {
            PhoneView()
        }
    }
}

#Preview {
    ContentView()
}
