// Swift essentials used by the Shelf app. Run with: swift essentials.swift

enum ReadingStatus: String, CaseIterable {
    case reading, unread, finished
}

struct Book {
    var title: String
    var author: String
    var pageCount: Int
    var pagesRead: Int = 0

    var progress: Double {
        guard pageCount > 0 else { return 0 }
        return min(Double(pagesRead) / Double(pageCount), 1)
    }

    var status: ReadingStatus {
        if pagesRead == 0 { return .unread }
        if pagesRead >= pageCount { return .finished }
        return .reading
    }
}

protocol Summarizing {
    var summary: String { get }
}

extension Book: Summarizing {
    var summary: String { "\(title) - \(pagesRead)/\(pageCount) pages" }
}

let books = [
    Book(title: "The Quiet Garden", author: "A. Example", pageCount: 320, pagesRead: 120),
    Book(title: "Notes on Small Systems", author: "B. Sample", pageCount: 210, pagesRead: 210),
    Book(title: "A Short Guide to Patience", author: "C. Demo", pageCount: 150),
    Book(title: "Maps of Nowhere", author: "D. Placeholder", pageCount: 480, pagesRead: 45)
]

// 1. Constants, variables and string interpolation
let appName = "Shelf"
var openCount = 0
openCount += 1
print("\(appName) opened \(openCount) time(s)")

// 2. Structs, computed properties and enums
for book in books {
    let percent = Int(book.progress * 100)
    print("\(book.title) by \(book.author): \(percent)% (\(book.status))")
}

// 3. Optionals
let found = books.first { $0.title.lowercased().contains("garden") }
if let found {
    print("Found: \(found.title)")
}
let missing = books.first { $0.title.contains("Zebra") }
print("Missing is nil: \(missing == nil)")

// 4. Closures with sorted, filter and map
let byProgress = books.sorted { $0.progress > $1.progress }
print(byProgress.map(\.title))
let unread = books.filter { $0.status == .unread }.map(\.title)
print("Unread: \(unread)")

// 5. CaseIterable and raw values
print(ReadingStatus.allCases.map(\.rawValue))

// 6. Protocols and extensions
print(books[0].summary)
