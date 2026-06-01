import Foundation

/// In-memory implementation used by SwiftUI previews and unit tests.
/// Because the app depends on `WeatherServicing`, swapping this in requires
/// zero changes to view models or views — that is the payoff of DI.
struct MockWeatherService: WeatherServicing {
    var locations: [GeoLocation] = GeoLocation.sampleList
    var forecast: Forecast = .sample
    var airQuality: AirQuality? = AirQuality(usAQI: 42)
    var delay: Duration = .zero

    var failSearch = false
    var failForecast = false

    func searchLocations(matching query: String) async throws -> [GeoLocation] {
        try await waitIfNeeded()
        if failSearch { throw WeatherError.badResponse }
        guard !query.isEmpty else { return locations }
        return locations.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    func loadForecast(for location: GeoLocation) async throws -> Forecast {
        try await waitIfNeeded()
        if failForecast { throw WeatherError.badResponse }
        return forecast
    }

    func loadAirQuality(for location: GeoLocation) async throws -> AirQuality {
        try await waitIfNeeded()
        guard let airQuality else { throw WeatherError.badResponse }
        return airQuality
    }

    private func waitIfNeeded() async throws {
        if delay > .zero { try await Task.sleep(for: delay) }
    }
}
