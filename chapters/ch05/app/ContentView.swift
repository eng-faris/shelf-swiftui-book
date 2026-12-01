import SwiftUI

struct ContentView: View {
    @State private var book = Book.samples[0]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(book.title)
                .font(.title2.bold())
            ProgressView(value: book.progress)
            PageStepper(pagesRead: $book.pagesRead, pageCount: book.pageCount)
            Text("\(Int(book.progress * 100))% read")
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

/// A child view that edits a value owned by its parent through a binding.
struct PageStepper: View {
    @Binding var pagesRead: Int
    let pageCount: Int

    var body: some View {
        Stepper("Pages read: \(pagesRead)", value: $pagesRead, in: 0...pageCount, step: 10)
    }
}

#Preview {
    ContentView()
}
