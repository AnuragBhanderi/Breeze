import Foundation
import Observation

/// Drives the city-search screen. Debounces typing and cancels the previous
/// request whenever a new keystroke arrives — so only the latest query wins.
@MainActor
@Observable
final class SearchViewModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded([GeoLocation])
        case empty
        case failed(String)
    }

    private(set) var state: State = .idle

    private let service: WeatherServicing
    private var searchTask: Task<Void, Never>?

    init(service: WeatherServicing) {
        self.service = service
    }

    func search(query: String) {
        // Cancel any in-flight search; the newest query supersedes it.
        searchTask?.cancel()

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else {
            state = .idle
            return
        }

        state = .loading
        searchTask = Task {
            do {
                // Debounce: wait a beat before hitting the network.
                try await Task.sleep(for: .milliseconds(300))
                let results = try await service.searchLocations(matching: trimmed)
                try Task.checkCancellation()
                state = results.isEmpty ? .empty : .loaded(results)
            } catch is CancellationError {
                // Superseded by a newer keystroke — ignore.
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }
}
