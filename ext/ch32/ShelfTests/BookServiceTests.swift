import Testing
import Foundation
@testable import Shelf

/// A URLProtocol that answers every request itself, so the tests never touch the network.
final class StubURLProtocol: URLProtocol {
    nonisolated(unsafe) static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?
    nonisolated(unsafe) static var lastURL: URL?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        StubURLProtocol.lastURL = request.url
        guard let handler = StubURLProtocol.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

// The stub keeps its answer in a shared variable, so these tests must not run at the same time.
@Suite(.serialized)
struct BookServiceTests {
    private let json = """
    [
      {"title": "Slow Mornings", "author": "E. Invented", "page_count": 180},
      {"title": "The Map Room", "author": "F. Fictional", "page_count": 260}
    ]
    """

    private func makeService() -> RemoteBookService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return RemoteBookService(
            baseURL: URL(string: "https://example.test/api")!,
            session: URLSession(configuration: configuration)
        )
    }

    private func respond(status: Int, body: String) {
        StubURLProtocol.handler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            return (response, Data(body.utf8))
        }
    }

    @Test func decodesBooksAndConvertsSnakeCaseKeys() async throws {
        respond(status: 200, body: json)
        let books = try await makeService().fetchBooks()
        #expect(books == [
            BookDTO(title: "Slow Mornings", author: "E. Invented", pageCount: 180),
            BookDTO(title: "The Map Room", author: "F. Fictional", pageCount: 260)
        ])
    }

    @Test func asksForBooksJsonUnderTheBaseURL() async throws {
        respond(status: 200, body: "[]")
        _ = try await makeService().fetchBooks()
        #expect(StubURLProtocol.lastURL?.absoluteString == "https://example.test/api/books.json")
    }

    @Test func aServerErrorBecomesBadStatus() async {
        respond(status: 500, body: "")
        do {
            _ = try await makeService().fetchBooks()
            Issue.record("Expected an error")
        } catch let error as BookServiceError {
            #expect(error == .badStatus(500))
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func brokenJSONBecomesInvalidData() async {
        respond(status: 200, body: "{ not json")
        do {
            _ = try await makeService().fetchBooks()
            Issue.record("Expected an error")
        } catch let error as BookServiceError {
            #expect(error == .invalidData)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func noConnectionBecomesOffline() async {
        StubURLProtocol.handler = { _ in throw URLError(.notConnectedToInternet) }
        do {
            _ = try await makeService().fetchBooks()
            Issue.record("Expected an error")
        } catch let error as BookServiceError {
            #expect(error == .offline)
            #expect(error.errorDescription?.contains("offline") == true)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @MainActor
    @Test func aDTOBecomesABook() {
        let book = BookDTO(title: "T", author: "A", pageCount: 100).makeBook()
        #expect(book.title == "T")
        #expect(book.pagesRead == 0)
        #expect(book.status == .unread)
    }
}
