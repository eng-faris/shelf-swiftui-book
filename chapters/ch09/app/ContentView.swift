import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    // A preset value so the chapter's screenshot shows a filtered list.
    @State private var searchText = "o"

    var body: some View {
        NavigationStack {
            BookListView(searchText: searchText)
                .navigationTitle("Shelf")
                .searchable(text: $searchText)
        }
        .task { seedIfNeeded() }
    }

    private func seedIfNeeded() {
        let stored = (try? modelContext.fetchCount(FetchDescriptor<Book>())) ?? 0
        guard stored == 0 else { return }
        for book in Book.makeSamples() {
            modelContext.insert(book)
        }
    }
}
