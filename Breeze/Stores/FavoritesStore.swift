import Foundation
import Observation

/// Persists the user's saved cities to `UserDefaults`. Shared app-wide via the
/// SwiftUI environment so any screen can read or toggle a favorite.
@MainActor
@Observable
final class FavoritesStore {
    private(set) var locations: [GeoLocation]

    private let defaults: UserDefaults
    private let key = "favorite_locations"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let decoded = try? JSONDecoder().decode([GeoLocation].self, from: data) {
            locations = decoded
        } else {
            locations = []
        }
    }

    func isFavorite(_ location: GeoLocation) -> Bool {
        locations.contains { $0.id == location.id }
    }

    func toggle(_ location: GeoLocation) {
        if let index = locations.firstIndex(where: { $0.id == location.id }) {
            locations.remove(at: index)
        } else {
            locations.append(location)
        }
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(locations) {
            defaults.set(data, forKey: key)
        }
    }
}
