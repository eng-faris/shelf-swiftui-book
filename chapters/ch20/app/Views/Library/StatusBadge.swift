import SwiftUI

extension ReadingStatus {
    /// A symbol and a semantic color for each status. The symbol means the
    /// status never depends on color alone.
    var symbol: String {
        switch self {
        case .reading: "book"
        case .unread: "circle.dashed"
        case .finished: "checkmark.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .reading: .blue
        case .unread: .secondary
        case .finished: .green
        }
    }
}

struct StatusBadge: View {
    let status: ReadingStatus

    var body: some View {
        Label(status.title, systemImage: status.symbol)
            .font(.caption.weight(.semibold))
            .foregroundStyle(status.tint)
    }
}
