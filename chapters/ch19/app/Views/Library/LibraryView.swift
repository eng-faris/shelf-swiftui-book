import SwiftUI
import SwiftData

struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Book.title) private var books: [Book]
    @State private var path: [Book] = []
    @State private var isImporting = false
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
                ToolbarItem {
                    if isImporting {
                        ProgressView()
                    } else {
                        Button("Import", systemImage: "square.and.arrow.down") {
                            Task { await importBooks() }
                        }
                    }
                }
                ToolbarItem {
                    Button("Add", systemImage: "plus") { showAdd = true }
                }
            }
            .sheet(isPresented: $showAdd) {
                AddBookView()
            }
            .task {
                // "-demoImport 1" runs the import at launch (screenshots only).
                if UserDefaults.standard.bool(forKey: "demoImport") {
                    try? await Task.sleep(for: .seconds(1))
                    await importBooks()
                }
            }
        }
    }

    private func importBooks() async {
        isImporting = true
        defer { isImporting = false }
        // The slow work runs off the main actor; we resume here on the main actor.
        let drafts = await BookImporter.parse(BookImporter.sampleText)
        for draft in drafts {
            modelContext.insert(Book(title: draft.title, author: draft.author, pageCount: draft.pageCount))
        }
    }
}
