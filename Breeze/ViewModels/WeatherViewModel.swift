import Foundation
import Observation

/// Loads the detail screen for one location.
///
/// Structured-concurrency showcase: the forecast and the air-quality reading
/// are independent network calls, so they run concurrently via `async let`.
/// The forecast is required (it throws to the failure state); air quality is
/// best-effort (a `try?` keeps a partial outage from blanking the screen).
@MainActor
@Observable
final class WeatherViewModel {
    enum State: Equatable {
        case loading
        case loaded(Forecast, AirQuality?)
        case failed(String)
    }

    private(set) var state: State = .loading
    let location: GeoLocation

    private let service: WeatherServicing

    init(location: GeoLocation, service: WeatherServicing) {
        self.location = location
        self.service = service
    }

    func load() async {
        state = .loading
        do {
            async let forecast = service.loadForecast(for: location)
            async let airQuality = service.loadAirQuality(for: location)

            let loadedForecast = try await forecast      // required
            let loadedAirQuality = try? await airQuality // best-effort

            state = .loaded(loadedForecast, loadedAirQuality)
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
