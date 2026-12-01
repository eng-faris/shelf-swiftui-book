import SwiftUI
import SwiftData

struct BookDetailView: View {
    @Bindable var book: Book
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Form {
            Section("Book") {
                LabeledContent("Author", value: book.author)
                LabeledContent("Pages", value: "\(book.pageCount)")
            }
            Section("Progress") {
                ProgressView(value: book.progress)
                    .tint(book.status.tint)
                PageScrubber(book: book)
                Stepper("Pages read: \(book.pagesRead)", value: $book.pagesRead, in: 0...book.pageCount, step: 10)
                HStack {
                    Text("Status")
                    Spacer()
                    StatusBadge(status: book.status)
                }
            }
            Section {
                Button("Mark as finished", systemImage: "checkmark.circle") {
                    // With Reduce Motion on, the change is applied without animation.
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.6)) {
                        book.pagesRead = book.pageCount
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(book.status == .finished)
            }
            .listRowBackground(Color.clear)
        }
        // Animates the progress bar whenever pagesRead changes (Stepper included).
        .animation(reduceMotion ? nil : .default, value: book.pagesRead)
        .sensoryFeedback(.success, trigger: book.status == .finished)
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Screenshot helper: "-demoFinish 1" jumps straight to the finished state.
            if UserDefaults.standard.bool(forKey: "demoFinish") {
                book.pagesRead = book.pageCount
            }
        }
    }
}
