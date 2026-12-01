import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 24) {
            Text("Modifier order")
                .font(.title2.bold())

            Text("padding, then background")
                .padding()
                .background(.yellow)

            Text("background, then padding")
                .background(.yellow)
                .padding()

            BookCardView(book: Book.samples[0])
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
