import SwiftUI

/// A ring that fills as progress grows. Circle().trim draws only part of the outline.
struct ProgressRing: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.3), lineWidth: 4)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))   // start at the top instead of the right
            Text("\(Int(progress * 100))")
                .font(.caption2.bold())
        }
        .frame(width: 38, height: 38)
        .accessibilityHidden(true)   // the cover already speaks the progress
    }
}

#Preview {
    ProgressRing(progress: 0.37)
        .padding()
        .background(.blue)
}
