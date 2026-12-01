import SwiftUI

/// A made-up "cover": a colored card built from the title, so the grid has something to show.
struct BookCoverView: View {
    let book: Book

    /// A stable hue from the title. (`hashValue` changes on every launch, so we add up the characters instead.)
    private var hue: Double {
        let sum = book.title.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return Double(sum % 360) / 360
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Spacer()
            Text(book.title)
                .font(.headline)
                .multilineTextAlignment(.leading)
            Text(book.author)
                .font(.caption)
            ProgressView(value: book.progress)
                .tint(.white)
        }
        .foregroundStyle(.white)
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 180, alignment: .leading)
        .background(Color(hue: hue, saturation: 0.55, brightness: 0.55), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}
