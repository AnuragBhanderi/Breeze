import SwiftUI

struct RootView: View {
    let service: WeatherServicing

    var body: some View {
        TabView {
            FavoritesView(service: service)
                .tabItem { Label("My Cities", systemImage: "list.star") }
            SearchView(service: service)
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
        }
    }
}

#Preview {
    RootView(service: MockWeatherService())
        .environment(FavoritesStore())
}
