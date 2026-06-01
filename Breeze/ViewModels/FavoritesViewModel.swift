import Foundation
import Observation

/// Loads current conditions for every saved city.
///
/// Structured-concurrency showcase #2: unlike `async let` (a fixed number of
/// child tasks), the number of favorites is dynamic — so this uses a
/// `withTaskGroup` to fan out one request per city in parallel, then collects
/// the results and restores the original order.
@MainActor
@Observable
final class FavoritesViewModel {
    struct Item: Identifiable, Sendable, Equatable {
        let location: GeoLocation
        let current: CurrentWeather?  // nil when that city's request failed
        var id: Int { location.id }
    }

    enum State: Equatable {
        case idle
        case loading
        case loaded([Item])
    }

    private(set) var state: State = .idle
    private let service: WeatherServicing

    init(service: WeatherServicing) {
        self.service = service
    }

    func load(locations: [GeoLocation]) async {
        guard !locations.isEmpty else {
            state = .loaded([])
            return
        }
        state = .loading

        let service = self.service  // capture the Sendable service, not self
        let items = await withTaskGroup(of: Item.self) { group in
            for location in locations {
                group.addTask {
                    let current = try? await service.loadForecast(for: location).current
                    return Item(location: location, current: current)
                }
            }
            var collected: [Item] = []
            for await item in group { collected.append(item) }
            return collected
        }

        // Results arrive out of order — restore the user's original ordering.
        let indexByID = Dictionary(
            uniqueKeysWithValues: locations.enumerated().map { ($1.id, $0) }
        )
        let ordered = items.sorted { (indexByID[$0.id] ?? 0) < (indexByID[$1.id] ?? 0) }
        state = .loaded(ordered)
    }
}
