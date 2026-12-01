import Testing
import Foundation
@testable import Shelf

/// Chapter 33: the loading logic, tested with services that answer exactly what the test says.
@MainActor
struct DiscoverModelTests {
    private let dto = BookDTO(title: "T", author: "A", pageCount: 100)

    /// A service that always gives the same result.
    private struct FixedService: BookService {
        let result: Result<[BookDTO], BookServiceError>
        func fetchBooks() async throws -> [BookDTO] { try result.get() }
    }

    /// A service that waits for a long time, so a test can cancel it.
    private struct SleepingService: BookService {
        func fetchBooks() async throws -> [BookDTO] {
            try await Task.sleep(for: .seconds(60))
            return []
        }
    }

    @Test func startsIdle() {
        #expect(DiscoverModel().state == .idle)
    }

    @Test func successShowsTheBooks() async {
        let model = DiscoverModel()
        await model.load(using: FixedService(result: .success([dto])))
        #expect(model.state == .loaded([dto]))
    }

    @Test func failureShowsTheErrorMessage() async {
        let model = DiscoverModel()
        await model.load(using: FixedService(result: .failure(.offline)))
        #expect(model.state == .failed(BookServiceError.offline.errorDescription!))
    }

    @Test func tryingAgainAfterAFailureCanSucceed() async {
        let model = DiscoverModel()
        let flaky = SampleBookService(failuresBeforeSuccess: 1, delay: .milliseconds(1))
        await model.load(using: flaky)
        guard case .failed = model.state else {
            Issue.record("The first load should fail")
            return
        }
        await model.load(using: flaky)
        #expect(model.state == .loaded(SampleBookService.books))
    }

    @Test func cancellingIsNotShownAsAnError() async {
        let model = DiscoverModel()
        let task = Task { await model.load(using: SleepingService()) }
        task.cancel()
        await task.value
        #expect(model.state == .idle)
    }
}
