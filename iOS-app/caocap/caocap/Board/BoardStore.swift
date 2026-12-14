//
//  BoardStore.swift
//  caocap
//
//  Keeps the one board on this device: what's drawn on it, and where you
//  were looking when you left.
//

import Foundation
import PaperKit

/// Saves and loads the board. There is one board for now, kept in the app's
/// private storage (Application Support), so it does not show up in the
/// Files app.
///
/// Two files:
/// - `board.paperkit`: the drawings, in PaperKit's own format.
/// - `view.json`: the spot and zoom you were looking at.
final class BoardStore {

    /// Where you were looking: the paper point at the middle of the screen,
    /// and the zoom. The middle (not the corner) is stored, so turning the
    /// iPad between visits still opens on the same spot.
    struct SavedView: Codable {
        var center: CGPoint
        var zoom: CGFloat
    }

    private let folder: URL
    private var boardFile: URL { folder.appending(path: "board.paperkit") }
    private var viewFile: URL { folder.appending(path: "view.json") }

    /// The save running right now, if any. Each new save waits for the one
    /// before it, so an older board can never land on top of a newer one.
    private var lastSave: Task<Bool, Never>?

    init() {
        let support = URL.applicationSupportDirectory
        folder = support.appending(path: "Board", directoryHint: .isDirectory)
        // try?: if the folder already exists this "fails", which is fine.
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    // MARK: - Loading

    /// The saved board, or nil on first launch.
    /// A file that can't be read is moved aside (not deleted), so a bug
    /// never silently throws work away, and the app starts with a fresh board.
    func loadBoard() -> PaperMarkup? {
        guard let data = try? Data(contentsOf: boardFile) else { return nil }
        do {
            return try PaperMarkup(dataRepresentation: data)
        } catch {
            let aside = folder.appending(path: "board-unreadable-\(Int(Date().timeIntervalSince1970)).paperkit")
            try? FileManager.default.moveItem(at: boardFile, to: aside)
            print("BoardStore: could not read the board, moved it to \(aside.lastPathComponent): \(error)")
            return nil
        }
    }

    /// The saved spot and zoom, or nil if there is none yet.
    func loadView() -> SavedView? {
        guard let data = try? Data(contentsOf: viewFile) else { return nil }
        return try? JSONDecoder().decode(SavedView.self, from: data)
    }

    // MARK: - Saving

    /// Saves the view, and the board too if it is given. Returns the save's
    /// task, so a caller can wait for it (the app does, when it goes to the
    /// background). The task's answer is false if the board could not be
    /// saved, so the caller can try again later.
    @discardableResult
    func save(board: PaperMarkup?, view: SavedView?) -> Task<Bool, Never> {
        let previous = lastSave
        let boardFile = boardFile, viewFile = viewFile
        let task = Task {
            _ = await previous?.value  // wait for the save before this one
            var boardSaved = true
            if let board {
                do {
                    // PaperKit turns the board into data. This runs off the
                    // main thread, so drawing doesn't stutter.
                    let data = try await board.dataRepresentation()
                    try await Self.write(data, to: boardFile)
                } catch {
                    boardSaved = false
                    print("BoardStore: could not save the board: \(error)")
                }
            }
            if let view {
                do {
                    let data = try JSONEncoder().encode(view)
                    try await Self.write(data, to: viewFile)
                } catch {
                    print("BoardStore: could not save the view: \(error)")
                }
            }
            return boardSaved
        }
        lastSave = task
        return task
    }

    /// Writes a file off the main thread. `.atomic` writes to a temporary
    /// file first and then swaps it in, so a crash halfway never leaves a
    /// half-written board behind.
    @concurrent
    private nonisolated static func write(_ data: Data, to url: URL) async throws {
        try data.write(to: url, options: .atomic)
    }
}
