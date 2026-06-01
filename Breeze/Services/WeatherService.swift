import Foundation

// MARK: - Abstraction (the seam that makes the app testable)

/// Everything the app needs from a weather backend. View models depend on this
/// protocol, never on a concrete type — so tests and previews can inject a mock.
protocol WeatherServicing: Sendable {
    func searchLocations(matching query: String) async throws -> [GeoLocation]
    func loadForecast(for location: GeoLocation) async throws -> Forecast
    func loadAirQuality(for location: GeoLocation) async throws -> AirQuality
}

// MARK: - Errors

enum WeatherError: Error, LocalizedError {
    case invalidURL
    case network(Error)
    case badResponse
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:    "Could not build the request URL."
        case .network:       "Could not reach the weather service. Check your connection."
        case .badResponse:   "The weather service returned an unexpected response."
        case .decoding:      "Could not read the weather data."
        }
    }
}

// MARK: - Network DTOs (mirror the JSON; never leak past the service)

struct ForecastDTO: Decodable, Sendable {
    struct Current: Decodable, Sendable {
        let temperature_2m: Double
        let apparent_temperature: Double
        let relative_humidity_2m: Int
        let weather_code: Int
        let wind_speed_10m: Double
    }
    struct Daily: Decodable, Sendable {
        let time: [String]
        let weather_code: [Int]
        let temperature_2m_max: [Double]
        let temperature_2m_min: [Double]
    }
    let current: Current
    let daily: Daily
}

struct AirQualityDTO: Decodable, Sendable {
    struct Current: Decodable, Sendable {
        let us_aqi: Int?
    }
    let current: Current
}

// MARK: - Live implementation

/// Talks to the free, key-less Open-Meteo APIs.
struct OpenMeteoService: WeatherServicing {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func searchLocations(matching query: String) async throws -> [GeoLocation] {
        var components = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        components?.queryItems = [
            URLQueryItem(name: "name", value: query),
            URLQueryItem(name: "count", value: "10"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]
        let response: GeocodingResponse = try await fetch(components?.url)
        return response.results ?? []
    }

    func loadForecast(for location: GeoLocation) async throws -> Forecast {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(location.latitude)),
            URLQueryItem(name: "longitude", value: String(location.longitude)),
            URLQueryItem(name: "current",
                         value: "temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m"),
            URLQueryItem(name: "daily",
                         value: "weather_code,temperature_2m_max,temperature_2m_min"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "forecast_days", value: "7"),
            URLQueryItem(name: "temperature_unit", value: "fahrenheit"),
            URLQueryItem(name: "wind_speed_unit", value: "mph")
        ]
        let dto: ForecastDTO = try await fetch(components?.url)
        return Forecast(dto: dto)
    }

    func loadAirQuality(for location: GeoLocation) async throws -> AirQuality {
        var components = URLComponents(string: "https://air-quality-api.open-meteo.com/v1/air-quality")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(location.latitude)),
            URLQueryItem(name: "longitude", value: String(location.longitude)),
            URLQueryItem(name: "current", value: "us_aqi")
        ]
        let dto: AirQualityDTO = try await fetch(components?.url)
        guard let aqi = dto.current.us_aqi else { throw WeatherError.badResponse }
        return AirQuality(usAQI: aqi)
    }

    // MARK: Generic request helper

    private func fetch<T: Decodable>(_ url: URL?) async throws -> T {
        guard let url else { throw WeatherError.invalidURL }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw WeatherError.network(error)
        }

        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw WeatherError.badResponse
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw WeatherError.decoding(error)
        }
    }
}
