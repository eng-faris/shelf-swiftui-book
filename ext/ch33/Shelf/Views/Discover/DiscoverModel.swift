import Foundation
import Observation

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
        do {
            state = .loaded(try await service.fetchBooks())
        } catch is CancellationError {
            // The screen went away while we were loading. That is not an error to show.
            state = .idle
        } catch let error as URLError where error.code == .cancelled {
            state = .idle
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
