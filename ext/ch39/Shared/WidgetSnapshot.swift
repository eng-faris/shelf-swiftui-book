import Foundation

/// The small amount of data the widget needs. The app writes it, the widget reads it.
/// This file is compiled into BOTH targets (the app and the widget).
nonisolated struct WidgetSnapshot: Codable, Equatable {
    struct Line: Codable, Equatable, Identifiable {
        var title: String
        var pagesRead: Int
        var pageCount: Int

        var id: String { title }
        var progress: Double {
            guard pageCount > 0 else { return 0 }
            return min(Double(pagesRead) / Double(pageCount), 1)
        }
    }

    /// The books being read, most advanced first.
    var reading: [Line]
    var totalPagesRead: Int

    static let empty = WidgetSnapshot(reading: [], totalPagesRead: 0)

    /// Invented data for the widget gallery and for the placeholder.
    static let sample = WidgetSnapshot(
        reading: [
            Line(title: "The Quiet Garden", pagesRead: 120, pageCount: 320),
            Line(title: "Maps of Nowhere", pagesRead: 45, pageCount: 480)
        ],
        totalPagesRead: 375
    )
}

/// Reads and writes the snapshot in a UserDefaults suite that the app and the widget share.
nonisolated struct SharedStore {
    /// The App Group identifier. Both targets must list it in their entitlements.
    static let groupID = "group.devplaceholder.shelf"
    private static let key = "widgetSnapshot"

    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    /// The store that uses the App Group.
    static var shared: SharedStore {
        SharedStore(defaults: UserDefaults(suiteName: groupID) ?? .standard)
    }

    func save(_ snapshot: WidgetSnapshot) throws {
        defaults.set(try JSONEncoder().encode(snapshot), forKey: Self.key)
    }

    /// Returns nil when nothing has been saved yet, or when the saved data cannot be read.
    func load() -> WidgetSnapshot? {
        guard let data = defaults.data(forKey: Self.key) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }
}
