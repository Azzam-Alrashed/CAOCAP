//
//  PadLink.swift
//  caocap
//
//  The iPad's side of the iPad ↔ Mac link.
//  Step 1: look for CAOCAP Macs on the local network with Bonjour
//  and remember their names. No connecting or sending yet.
//

import Network
import Observation

@Observable
final class PadLink {
    /// Names of the CAOCAP Macs currently visible, e.g. "Azzam's MacBook Pro".
    private(set) var macNames: [String] = []
    private(set) var failure: String?
    private var task: Task<Void, Never>?

    /// Must match the Mac's service type and the Info.plist NSBonjourServices entry.
    static let serviceType = "_caocap._tcp"

    func start() {
        guard task == nil else { return }  // already looking
        task = Task {
            do {
                // A browser watches the network for one Bonjour service type.
                let browser = NetworkBrowser(for: .bonjour(Self.serviceType))

                // The closure runs every time the list of Macs changes,
                // with the full current list each time.
                try await browser.run { [weak self] endpoints in
                    self?.macNames = endpoints.map(\.name)
                }
            } catch {
                failure = "\(error)"
            }
        }
    }
}
