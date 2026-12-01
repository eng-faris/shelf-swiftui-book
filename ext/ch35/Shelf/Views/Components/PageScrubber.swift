import SwiftUI
import SwiftData

/// A bar you can drag to set the pages read. DragGesture reports the finger's position.
struct PageScrubber: View {
    @Bindable var book: Book

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(.quaternary)
                Capsule()
                    .fill(book.status.tint)
                    .frame(width: max(proxy.size.width * book.progress, 0))
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let fraction = min(max(value.location.x / proxy.size.width, 0), 1)
                        book.pagesRead = Int((fraction * Double(book.pageCount)).rounded())
                    }
            )
        }
        .frame(height: 16)
        // A drag cannot be done with VoiceOver, so we offer the same change as an adjustable control.
        .accessibilityElement()
        .accessibilityLabel("Reading position")
        .accessibilityValue(String(localized: "\(book.pagesRead) of \(pagesText(book.pageCount))"))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: book.pagesRead = min(book.pagesRead + 10, book.pageCount)
            case .decrement: book.pagesRead = max(book.pagesRead - 10, 0)
            @unknown default: break
            }
        }
    }
}
