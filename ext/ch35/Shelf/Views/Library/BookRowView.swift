import SwiftUI

struct BookRowView: View {
    let book: Book

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // At large text sizes the badge moves under the title instead of squeezing it.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    Text(book.title).font(.headline)
                    Spacer()
                    StatusBadge(status: book.status)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(book.title).font(.headline)
                    StatusBadge(status: book.status)
                }
            }
            Text(book.author)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ProgressView(value: book.progress)
                .tint(book.status.tint)
            Text("\(book.pagesRead) of \(pagesText(book.pageCount))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        // VoiceOver reads one sentence per book instead of five separate pieces.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: "\(book.title), by \(book.author)"))
        .accessibilityValue(String(localized: "\(book.status.title), \(book.pagesRead) of \(pagesText(book.pageCount))"))
    }
}
