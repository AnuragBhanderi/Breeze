import SwiftUI

@main
struct BreezeApp: App {
    /// Composition root: the one place the live service is created and injected.
    private let service: WeatherServicing = OpenMeteoService()

    var body: some Scene {
        WindowGroup {
            SearchView(service: service)
        }
    }
}
