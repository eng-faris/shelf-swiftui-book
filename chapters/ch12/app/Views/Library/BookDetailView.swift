import SwiftUI
import SwiftData

struct BookDetailView: View {
    @Bindable var book: Book

    var body: some View {
        Form {
            Section("Book") {
                LabeledContent("Author", value: book.author)
                LabeledContent("Pages", value: "\(book.pageCount)")
            }
            Section("Progress") {
                ProgressView(value: book.progress)
                Stepper("Pages read: \(book.pagesRead)", value: $book.pagesRead, in: 0...book.pageCount, step: 10)
                LabeledContent("Status", value: book.status.title)
            }
        }
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
