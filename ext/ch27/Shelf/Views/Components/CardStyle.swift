import SwiftUI

/// A reusable look: rounded, shadowed card. A ViewModifier packages several modifiers under one name.
struct CardStyle: ViewModifier {
    @Environment(\.coverCornerRadius) private var radius

    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: radius))
            .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
    }
}

extension View {
    func cardStyle() -> some View { modifier(CardStyle()) }
}
