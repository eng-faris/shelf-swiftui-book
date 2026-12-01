import Foundation
import Observation
import os

/// The three things a screen that loads data can show, plus "not started".
nonisolated enum LoadState<Value>: Equatable where Value: Equatable {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
}

/// Holds the state of one load. The screen only draws it. Because it has no UI in it, it is easy to test.
@Observable
final class DiscoverModel {
    private(set) var state: LoadState<[BookDTO]> = .idle

    func load(using service: any BookService) async {
        state = .loading
        Log.network.info("Loading books")
        do {
            let books = try await service.fetchBooks()
            Log.network.info("Loaded \(books.count) books")
            if let first = books.first {
                // The same value twice. By default a string in a log is private (redacted), unless we say .public.
                Log.network.info("First title, default privacy: \(first.title)")
                Log.network.info("First title, public: \(first.title, privacy: .public)")
            }
            state = .loaded(books)
        } catch is CancellationError {
            // The screen went away while we were loading. That is not an error to show.
            Log.network.debug("Load cancelled")
            state = .idle
        } catch let error as URLError where error.code == .cancelled {
            Log.network.debug("Load cancelled by the URL system")
            state = .idle
        } catch {
            Log.network.error("Load failed: \(error.localizedDescription, privacy: .public)")
            state = .failed(error.localizedDescription)
        }
    }
}
