import SwiftUI

struct WeatherView: View {
    @Environment(FavoritesStore.self) private var favorites
    @State private var viewModel: WeatherViewModel

    init(location: GeoLocation, service: WeatherServicing) {
        _viewModel = State(initialValue: WeatherViewModel(location: location, service: service))
    }

    var body: some View {
        content
            .navigationTitle(viewModel.location.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    let isFavorite = favorites.isFavorite(viewModel.location)
                    Button {
                        favorites.toggle(viewModel.location)
                    } label: {
                        Image(systemName: isFavorite ? "star.fill" : "star")
                    }
                    .accessibilityLabel(isFavorite ? "Remove from My Cities" : "Add to My Cities")
                }
            }
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView("Loading forecast…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let message):
            ContentUnavailableView {
                Label("Couldn't load weather", systemImage: "cloud.slash")
            } description: {
                Text(message)
            } actions: {
                Button("Retry") { Task { await viewModel.load() } }
            }
        case .loaded(let forecast, let airQuality):
            ScrollView {
                VStack(spacing: 20) {
                    CurrentWeatherCard(current: forecast.current, airQuality: airQuality)
                    DailyForecastList(days: forecast.daily)
                }
                .padding()
            }
        }
    }
}

#Preview("Loaded") {
    NavigationStack {
        WeatherView(location: .sample, service: MockWeatherService())
    }
    .environment(FavoritesStore(defaults: UserDefaults(suiteName: "preview")!))
}

#Preview("Failure") {
    NavigationStack {
        WeatherView(location: .sample, service: MockWeatherService(failForecast: true))
    }
    .environment(FavoritesStore(defaults: UserDefaults(suiteName: "preview")!))
}
