import Testing
import SwiftData
import Foundation
@testable import Shelf

/// Chapter 34: exporting the shelf to JSON and importing it again.
@MainActor
struct BackupTests {
    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: Book.self, ReadingSession.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    private func fetchBooks(_ container: ModelContainer) throws -> [Book] {
        try container.mainContext.fetch(FetchDescriptor<Book>())
    }

    @Test func aShelfSurvivesTheRoundTrip() throws {
        let source = try makeContainer()
        SampleData.seedIfNeeded(in: source.mainContext)
        let original = BackupService.makeBackup(from: try fetchBooks(source))

        let data = try BackupService.encode(original)
        let decoded = try BackupService.decode(data)
        #expect(decoded == original)

        let target = try makeContainer()
        let added = BackupService.restore(decoded, into: target.mainContext, existing: [])
        #expect(added == 4)
        #expect(try target.mainContext.fetchCount(FetchDescriptor<ReadingSession>()) == 6)
        // The restored shelf makes exactly the same backup as the original one.
        #expect(BackupService.makeBackup(from: try fetchBooks(target)) == original)
    }

    @Test func importingTwiceDoesNotDuplicateBooks() throws {
        let container = try makeContainer()
        let file = BackupFile(version: 1, books: [
            BackupBook(title: "T", author: "A", pageCount: 100, pagesRead: 10, sessions: [])
        ])
        #expect(BackupService.restore(file, into: container.mainContext, existing: []) == 1)
        #expect(BackupService.restore(file, into: container.mainContext, existing: try fetchBooks(container)) == 0)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<Book>()) == 1)
    }

    @Test func theFileIsReadableJSONWithAVersion() throws {
        let file = BackupFile(version: 1, books: [
            BackupBook(title: "T", author: "A", pageCount: 100, pagesRead: 0, sessions: [])
        ])
        let text = String(decoding: try BackupService.encode(file), as: UTF8.self)
        #expect(text.contains("\"version\" : 1"))
        #expect(text.contains("\"title\" : \"T\""))
    }

    @Test func aFileThatIsNotABackupIsRefused() {
        #expect(throws: BackupError.notABackup) {
            try BackupService.decode(Data("this is not json".utf8))
        }
        #expect(throws: BackupError.notABackup) {
            try BackupService.decode(Data("{\"version\": 1}".utf8))
        }
    }

    @Test func aNewerVersionIsRefusedWithItsNumber() {
        #expect(throws: BackupError.newerVersion(99)) {
            try BackupService.decode(Data("{\"version\": 99, \"books\": []}".utf8))
        }
    }
}
