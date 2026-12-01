import Foundation
import SwiftData
import os
import SwiftUI
import UniformTypeIdentifiers

// A backup file is plain JSON that we design ourselves. It does not contain SwiftData objects,
// only simple values, so the file stays readable even if the app's models change later.

nonisolated struct BackupFile: Codable, Equatable, Sendable {
    static let currentVersion = 1
    var version: Int
    var books: [BackupBook]
}

nonisolated struct BackupBook: Codable, Equatable, Sendable {
    var title: String
    var author: String
    var pageCount: Int
    var pagesRead: Int
    var sessions: [BackupSession]
}

nonisolated struct BackupSession: Codable, Equatable, Sendable {
    var date: Date
    var pages: Int
}

nonisolated enum BackupError: Error, Equatable, LocalizedError {
    case notABackup
    case newerVersion(Int)

    var errorDescription: String? {
        switch self {
        case .notABackup: String(localized: "This file is not a Shelf backup.")
        case .newerVersion(let version): String(localized: "This backup was made by a newer version of Shelf (file version \(version)).")
        }
    }
}

nonisolated enum BackupService {
    /// Turns the books on the shelf into a backup. Books and sessions are sorted so that the same shelf always gives the same file.
    @MainActor
    static func makeBackup(from books: [Book]) -> BackupFile {
        let items = books.sorted { $0.title < $1.title }.map { book in
            BackupBook(
                title: book.title, author: book.author, pageCount: book.pageCount, pagesRead: book.pagesRead,
                sessions: book.sessions.sorted { $0.date < $1.date }.map { BackupSession(date: $0.date, pages: $0.pages) }
            )
        }
        return BackupFile(version: BackupFile.currentVersion, books: items)
    }

    static func encode(_ file: BackupFile) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(file)
    }

    static func decode(_ data: Data) throws -> BackupFile {
        struct VersionOnly: Decodable { let version: Int }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        // Read the version first. A newer file may have a shape we cannot read, and we want to say why.
        guard let found = try? decoder.decode(VersionOnly.self, from: data) else { throw BackupError.notABackup }
        guard found.version <= BackupFile.currentVersion else { throw BackupError.newerVersion(found.version) }
        guard let file = try? decoder.decode(BackupFile.self, from: data) else { throw BackupError.notABackup }
        return file
    }

    /// Adds the books of a backup that are not on the shelf yet (same title and author). Returns how many were added.
    @MainActor
    static func restore(_ file: BackupFile, into context: ModelContext, existing: [Book]) -> Int {
        func key(_ title: String, _ author: String) -> String { title + "\u{1F}" + author }
        var known = Set(existing.map { key($0.title, $0.author) })
        var added = 0
        for item in file.books where !known.contains(key(item.title, item.author)) {
            known.insert(key(item.title, item.author))
            let book = Book(title: item.title, author: item.author, pageCount: item.pageCount, pagesRead: item.pagesRead)
            context.insert(book)
            for entry in item.sessions {
                let session = ReadingSession(date: entry.date, pages: entry.pages)
                context.insert(session)
                session.book = book
            }
            added += 1
        }
        Log.backup.info("Restore finished: \(added) added, \(file.books.count - added) skipped")
        return added
    }
}

/// What the share sheet receives: a file named Shelf-backup.json.
nonisolated struct BackupDocument: Transferable {
    let file: BackupFile

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .json) { document in
            let url = FileManager.default.temporaryDirectory.appending(path: "Shelf-backup.json")
            try BackupService.encode(document.file).write(to: url)
            return SentTransferredFile(url)
        }
    }
}
