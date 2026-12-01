import SwiftData

/// Inserts the invented sample books once, into an empty store.
enum SampleData {
    static func seedIfNeeded(in context: ModelContext) {
        let stored = (try? context.fetchCount(FetchDescriptor<Book>())) ?? 0
        guard stored == 0 else { return }
        for book in Book.makeSamples() {
            context.insert(book)
        }
    }
}
