import Foundation

/// US Air Quality Index for a location, with the standard EPA category band.
struct AirQuality: Sendable, Equatable {
    let usAQI: Int

    var category: String {
        switch usAQI {
        case ..<51: "Good"
        case ..<101: "Moderate"
        case ..<151: "Unhealthy for sensitive groups"
        case ..<201: "Unhealthy"
        case ..<301: "Very unhealthy"
        default: "Hazardous"
        }
    }
}
