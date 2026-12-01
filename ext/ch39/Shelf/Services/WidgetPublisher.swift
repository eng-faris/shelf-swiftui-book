import Foundation
import WidgetKit
import os

extension WidgetSnapshot {
    /// Builds the snapshot from the stored books: up to three books that are being read,
    /// the most advanced first (ties are ordered by title so the result is always the same).
    static func make(from books: [Book]) -> WidgetSnapshot {
        let reading = books
            .filter { $0.status == .reading }
            .sorted { a, b in
                a.progress == b.progress ? a.title < b.title : a.progress > b.progress
            }
            .prefix(3)
            .map { Line(title: $0.title, pagesRead: $0.pagesRead, pageCount: $0.pageCount) }
        return WidgetSnapshot(
            reading: Array(reading),
            totalPagesRead: books.reduce(0) { $0 + $1.pagesRead }
        )
    }
}

enum WidgetPublisher {
    /// Saves the snapshot and asks WidgetKit to refresh every Shelf widget.
    static func publish(_ snapshot: WidgetSnapshot) {
        // UI tests run on an empty in-memory store; they must not change what a real widget shows.
        guard !UserDefaults.standard.bool(forKey: "uiTesting") else { return }
        do {
            try SharedStore.shared.save(snapshot)
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            Log.widget.error("Could not save the widget data: \(error.localizedDescription, privacy: .public)")
        }
    }
}
