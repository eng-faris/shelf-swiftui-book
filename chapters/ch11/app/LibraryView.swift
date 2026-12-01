import SwiftUI
import SwiftData

struct LibraryView: View {
    @Query(sort: \Book.title) private var books: [Book]
    // The launch argument "-demoRoute sheet" opens the add sheet at launch (used for screenshots).
    @State private var showAdd = UserDefaults.standard.string(forKey: "demoRoute") == "sheet"

    var body: some View {
        NavigationStack {
            List(books) { book in
                NavigationLink(value: book) {
                    BookRowView(book: book)
                }
            }
            .navigationTitle("Shelf")
            .navigationDestination(for: Book.self) { book in
                BookDetailView(book: book)
            }
            .toolbar {
                Button("Add", systemImage: "plus") { showAdd = true }
            }
            .sheet(isPresented: $showAdd) {
                AddBookView()
            }
        }
    }
}
