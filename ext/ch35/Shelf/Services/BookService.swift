import Foundation

/// What the server sends for one book. "page_count" in the JSON becomes pageCount here.
nonisolated struct BookDTO: Codable, Equatable, Sendable {
    let title: String
    let author: String
    let pageCount: Int
}

/// Everything that can go wrong while loading books, in words a reader can understand.
nonisolated enum BookServiceError: Error, Equatable, LocalizedError {
    case offline
    case badStatus(Int)
    case invalidResponse
    case invalidData

    var errorDescription: String? {
        switch self {
        case .offline: String(localized: "You appear to be offline. Check your connection and try again.")
        case .badStatus(let code): String(localized: "The server answered with an error (\(code)).")
        case .invalidResponse: String(localized: "The server's answer was not understood.")
        case .invalidData: String(localized: "The books could not be read from the server's answer.")
        }
    }
}

/// A protocol, so the app can use a real server, a fake one, or a stub in tests.
nonisolated protocol BookService: Sendable {
    func fetchBooks() async throws -> [BookDTO]
}

/// Loads books from a JSON file on a server.
nonisolated struct RemoteBookService: BookService {
    let baseURL: URL
    let session: URLSession

    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    func fetchBooks() async throws -> [BookDTO] {
        let url = baseURL.appending(path: "books.json")
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch let error as URLError where error.code == .notConnectedToInternet {
            throw BookServiceError.offline
        }
        guard let http = response as? HTTPURLResponse else { throw BookServiceError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw BookServiceError.badStatus(http.statusCode) }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        do {
            return try decoder.decode([BookDTO].self, from: data)
        } catch {
            throw BookServiceError.invalidData
        }
    }
}

extension BookDTO {
    /// Turns what the server sent into a SwiftData model. Models live on the main actor.
    @MainActor
    func makeBook() -> Book {
        Book(title: title, author: author, pageCount: pageCount)
    }
}
