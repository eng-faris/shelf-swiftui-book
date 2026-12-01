import SwiftUI
import SwiftData

struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Book.title) private var books: [Book]
    @State private var path: [Book] = []
    @State private var isImporting = false
    // "list" or "grid". The launch argument "-layout grid" overrides it (used for screenshots).
    @AppStorage("layout") private var layout = "list"
    // The launch argument "-demoRoute sheet" opens the add sheet at launch (used for screenshots).
    @State private var showAdd = UserDefaults.standard.string(forKey: "demoRoute") == "sheet"
    // "-demoRoute discover" opens the Discover sheet at launch (used for screenshots).
    @State private var showDiscover = UserDefaults.standard.string(forKey: "demoRoute") == "discover"

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if layout == "grid" {
                    BookGridView(books: books)
                } else {
                    List(books) { book in
                        NavigationLink(value: book) {
                            BookRowView(book: book)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                modelContext.delete(book)
                            }
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: false) {
                            Button("Add 10 pages", systemImage: "plus") {
                                book.pagesRead = min(book.pagesRead + 10, book.pageCount)
                            }
                            .tint(.green)
                        }
                        .contextMenu {
                            Button("Finish", systemImage: "checkmark.circle") {
                                book.pagesRead = book.pageCount
                            }
                            Button("Start over", systemImage: "arrow.counterclockwise") {
                                book.pagesRead = 0
                            }
                        }
                    }
                }
            }
            .navigationTitle("Shelf")
            .navigationDestination(for: Book.self) { book in
                BookDetailView(book: book)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(
                        layout == "grid" ? LocalizedStringKey("Show as list") : LocalizedStringKey("Show as grid"),
                        systemImage: layout == "grid" ? "list.bullet" : "square.grid.2x2"
                    ) {
                        layout = layout == "grid" ? "list" : "grid"
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Discover", systemImage: "globe") { showDiscover = true }
                }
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
            .sheet(isPresented: $showDiscover) {
                NavigationStack { DiscoverView() }
            }
            .task {
                // "-demoRoute detail" opens the first sample book's detail page (screenshots only).
                if UserDefaults.standard.string(forKey: "demoRoute") == "detail" {
                    try? await Task.sleep(for: .seconds(1))
                    if let first = books.first(where: { $0.title == "The Quiet Garden" }) { path = [first] }
                }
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
        let drafts = await BookImporter.parse(BookImporter.sampleText)
        for draft in drafts {
            modelContext.insert(Book(title: draft.title, author: draft.author, pageCount: draft.pageCount))
        }
    }
}
