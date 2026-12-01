import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Book.title) private var books: [Book]
    @State private var path: [Book] = []

    var body: some View {
        NavigationStack(path: $path) {
            List(books) { book in
                NavigationLink(value: book) {
                    BookRowView(book: book)
                }
            }
            .navigationTitle("Shelf")
            .navigationDestination(for: Book.self) { book in
                BookDetailView(book: book)
            }
        }
        .task { prepare() }
    }

    private func prepare() {
        let stored = (try? modelContext.fetchCount(FetchDescriptor<Book>())) ?? 0
        if stored == 0 {
            for book in Book.makeSamples() { modelContext.insert(book) }
        }
        // The launch argument "-demoRoute detail" opens the first book directly,
        // so a screenshot can show the detail screen without a tap.
        if UserDefaults.standard.string(forKey: "demoRoute") == "detail" {
            let descriptor = FetchDescriptor<Book>(sortBy: [SortDescriptor(\.title)])
            if let first = try? modelContext.fetch(descriptor).first {
                path.append(first)
            }
        }
    }
}
