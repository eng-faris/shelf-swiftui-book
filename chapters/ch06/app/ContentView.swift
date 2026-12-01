import SwiftUI

struct ContentView: View {
    @Environment(Library.self) private var library

    var body: some View {
        List {
            Section("\(library.finishedCount) of \(library.books.count) finished") {
                ForEach(library.books) { book in
                    BookRowView(book: book)
                        .swipeActions {
                            Button("Finish") {
                                library.markFinished(book.id)
                            }
                            .tint(.green)
                        }
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(Library())
}
