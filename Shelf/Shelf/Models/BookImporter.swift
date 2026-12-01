import Foundation

/// A plain value that is safe to send between concurrency domains.
struct BookDraft: Sendable {
    let title: String
    let author: String
    let pageCount: Int
}

enum BookImporter {
    /// Invented sample text, in "title;author;pages" lines.
    static let sampleText = """
    Slow Mornings;E. Invented;180
    The Map Room;F. Fictional;260
    """

    /// @concurrent makes this async function run off the main actor,
    /// even though the project's default isolation is MainActor.
    @concurrent
    static func parse(_ text: String) async -> [BookDraft] {
        // Stands in for real work (a file read or a network call).
        try? await Task.sleep(for: .seconds(1))
        return text.split(separator: "\n").compactMap { line in
            let parts = line.split(separator: ";").map { $0.trimmingCharacters(in: .whitespaces) }
            guard parts.count == 3, let pages = Int(parts[2]) else { return nil }
            return BookDraft(title: parts[0], author: parts[1], pageCount: pages)
        }
    }
}
