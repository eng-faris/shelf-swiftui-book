import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Book.title) private var books: [Book]

    var body: some View {
        List {
            Section("Stored books: \(books.count)") {
                ForEach(books) { book in
                    BookRowView(book: book)
                }
            }
        }
        .task { seedIfNeeded() }
    }

    /// Inserts the sample books only when the store is empty,
    /// so a second launch does not add them again.
    private func seedIfNeeded() {
        let stored = (try? modelContext.fetchCount(FetchDescriptor<Book>())) ?? 0
        guard stored == 0 else { return }
        for book in Book.makeSamples() {
            modelContext.insert(book)
        }
    }
}
