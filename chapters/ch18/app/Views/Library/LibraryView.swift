import SwiftUI
import SwiftData

struct LibraryView: View {
    @Query(sort: \Book.title) private var books: [Book]
    @State private var path: [Book] = []
    // The launch argument "-demoRoute sheet" opens the add sheet at launch (used for screenshots).
    @State private var showAdd = UserDefaults.standard.string(forKey: "demoRoute") == "sheet"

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
            .toolbar {
                Button("Add", systemImage: "plus") { showAdd = true }
            }
            .sheet(isPresented: $showAdd) {
                AddBookView()
            }
            .onChange(of: books.count, initial: true) {
                // "-demoRoute detail" opens the first book once the data has loaded (screenshots only).
                if UserDefaults.standard.string(forKey: "demoRoute") == "detail",
                   path.isEmpty, let first = books.first {
                    path.append(first)
                }
            }
        }
    }
}
