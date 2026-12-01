import SwiftUI

/// A stand-in for a real server, with invented books. The app uses it so that every screen can be seen
/// and tested without a network. It can be slow or fail, to show the loading and error screens.
actor SampleBookService: BookService {
    static let books = [
        BookDTO(title: "Slow Mornings", author: "E. Invented", pageCount: 180),
        BookDTO(title: "The Map Room", author: "F. Fictional", pageCount: 260),
        BookDTO(title: "Evening Notes", author: "G. Imagined", pageCount: 140)
    ]

    private var failuresLeft: Int
    private let delay: Duration

    init(failuresBeforeSuccess: Int = 0, delay: Duration = .milliseconds(800)) {
        self.failuresLeft = failuresBeforeSuccess
        self.delay = delay
    }

    func fetchBooks() async throws -> [BookDTO] {
        try await Task.sleep(for: delay)
        if failuresLeft > 0 {
            failuresLeft -= 1
            throw BookServiceError.offline
        }
        return Self.books
    }

    /// "-demoFail 1" makes the first request fail (the second one works). "-demoSlow 1" never finishes in time for a screenshot.
    static func fromLaunchArguments() -> SampleBookService {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "demoSlow") { return SampleBookService(delay: .seconds(300)) }
        return SampleBookService(failuresBeforeSuccess: defaults.bool(forKey: "demoFail") ? 1 : 0)
    }
}

extension SampleBookService {
    /// One shared instance, created once. It keeps the count of failures, so it must not be created again on every read.
    static let shared = SampleBookService.fromLaunchArguments()
}

extension EnvironmentValues {
    /// Which service the screens use. Tests and previews can put a different one here.
    @Entry var bookService: any BookService = SampleBookService.shared
}
