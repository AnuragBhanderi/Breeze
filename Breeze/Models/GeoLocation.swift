import Foundation

/// A geographic place returned by the Open-Meteo geocoding API.
struct GeoLocation: Identifiable, Hashable, Sendable, Codable {
    let id: Int
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String?
    let admin1: String?  // State / region, when available.

    /// "California, United States" — the bits below the city name.
    var subtitle: String {
        [admin1, country]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }
}

/// Wrapper matching the geocoding endpoint's JSON shape.
struct GeocodingResponse: Decodable, Sendable {
    let results: [GeoLocation]?
}

// MARK: - Sample data (previews & tests)

extension GeoLocation {
    static let sample = GeoLocation(
        id: 1,
        name: "San Francisco",
        latitude: 37.7749,
        longitude: -122.4194,
        country: "United States",
        admin1: "California"
    )

    static let sampleList: [GeoLocation] = [
        sample,
        GeoLocation(id: 2, name: "San Diego", latitude: 32.7157, longitude: -117.1611,
                    country: "United States", admin1: "California"),
        GeoLocation(id: 3, name: "Austin", latitude: 30.2672, longitude: -97.7431,
                    country: "United States", admin1: "Texas"),
        GeoLocation(id: 4, name: "London", latitude: 51.5074, longitude: -0.1278,
                    country: "United Kingdom", admin1: "England")
    ]
}
