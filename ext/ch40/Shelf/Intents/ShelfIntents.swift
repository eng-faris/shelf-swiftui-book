import AppIntents
import SwiftData

/// "Log pages": adds pages to the book the reader is reading. Shortcuts and Siri can run it
/// without opening Shelf.
nonisolated struct LogPagesIntent: AppIntent {
    static let title: LocalizedStringResource = "Log pages"
    static let description = IntentDescription("Adds pages to the book you are reading.")

    @Parameter(title: "Pages", default: 10, inclusiveRange: (1, 1000))
    var pages: Int

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = AppContainer.shared.mainContext
        let result = try PageLogger.logPages(pages, in: context)
        // The widget of Chapter 39 should show the new value too.
        let books = (try? context.fetch(FetchDescriptor<Book>())) ?? []
        WidgetPublisher.publish(WidgetSnapshot.make(from: books))
        return .result(dialog: "Logged \(pagesText(result.added)) in \(result.title).")
    }
}

/// "What am I reading?": says the title and the progress of the current book.
nonisolated struct CurrentBookIntent: AppIntent {
    static let title: LocalizedStringResource = "What am I reading?"
    static let description = IntentDescription("Tells you which book you are reading and how far you have got.")

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = AppContainer.shared.mainContext
        guard let book = try PageLogger.currentBook(in: context) else {
            throw LogPagesError.noBookInProgress
        }
        return .result(dialog: "You are reading \(book.title), \(PageLogger.percent(of: book)) percent done.")
    }
}

/// Makes both intents available in the Shortcuts app and to Siri without any setup by the reader.
nonisolated struct ShelfShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogPagesIntent(),
            phrases: ["Log pages in \(.applicationName)", "Add pages to \(.applicationName)"],
            shortTitle: "Log pages",
            systemImageName: "plus.circle"
        )
        AppShortcut(
            intent: CurrentBookIntent(),
            phrases: ["What am I reading in \(.applicationName)"],
            shortTitle: "What am I reading?",
            systemImageName: "book"
        )
    }
}
