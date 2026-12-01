import SwiftUI

/// A container that takes its content from a @ViewBuilder closure, like VStack does.
struct Card<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            content
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview("Card") {
    Card(title: "Pages read") {
        Text("375").font(.largeTitle.bold())
        Text("across 4 books").font(.footnote)
    }
    .padding()
}

#Preview("Card, large text", traits: .sizeThatFitsLayout) {
    Card(title: "Pages read") {
        Text("375").font(.largeTitle.bold())
    }
    .environment(\.dynamicTypeSize, .accessibility2)
    .padding()
}
