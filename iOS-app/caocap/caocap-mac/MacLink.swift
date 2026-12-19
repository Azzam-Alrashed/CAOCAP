//
//  MacLink.swift
//  caocap-mac
//
//  The Mac's side of the iPad ↔ Mac link.
//  Step 1: tell the local network "a CAOCAP Mac is here" with Bonjour,
//  so the iPad can find it without typing an address.
//

import Network
import Observation

@Observable
final class MacLink {
    /// What the Mac window shows.
    enum Status: Equatable {
        case starting
        case advertising        // visible on the network
        case failed(String)
    }

    private(set) var status: Status = .starting
    private var task: Task<Void, Never>?

    /// The Bonjour service type. The iPad looks for this exact name.
    static let serviceType = "_caocap._tcp"

    func start() {
        guard task == nil else { return }  // already running
        task = Task {
            do {
                // A listener waits for incoming connections.
                // `.bonjour(type:)` also announces it on the network;
                // with no name given, macOS uses the Mac's own name.
                // `{ TCP() }` = plain TCP for now; TLS comes with pairing.
                let listener = try NetworkListener(for: .bonjour(type: Self.serviceType)) {
                    TCP()
                }
                .onStateUpdate { [weak self] _, state in
                    switch state {
                    case .ready: self?.status = .advertising
                    case .failed(let error): self?.status = .failed("\(error)")
                    default: break
                    }
                }

                // Runs until cancelled. Each iPad that connects arrives here.
                // Step 1 only advertises, so we don't talk to it yet.
                try await listener.run { _ in }
            } catch {
                status = .failed("\(error)")
            }
        }
    }
}
