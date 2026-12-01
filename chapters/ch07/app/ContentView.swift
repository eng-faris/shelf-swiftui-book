import SwiftUI

struct ContentView: View {
    @State private var title = ""
    @State private var author = ""
    @State private var pageCount = 200

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Book") {
                    TextField("Title", text: $title)
                    TextField("Author", text: $author)
                }
                Section("Length") {
                    Stepper("Pages: \(pageCount)", value: $pageCount, in: 1...2000, step: 10)
                }
                Section {
                    Button("Save") {
                        // Saving arrives with SwiftData in the next chapter.
                    }
                    .disabled(!canSave)
                }
            }
            .navigationTitle("New Book")
        }
    }
}

#Preview {
    ContentView()
}
