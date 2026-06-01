import SwiftUI

@main
struct BreezeApp: App {
    /// Composition root: the one place the live service is created and injected.
    private let service: WeatherServicing = OpenMeteoService()
    @State private var favorites = FavoritesStore()

    var body: some Scene {
        WindowGroup {
            RootView(service: service)
                .environment(favorites)
        }
    }
}
