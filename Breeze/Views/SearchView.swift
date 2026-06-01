import SwiftUI

struct SearchView: View {
    @State private var viewModel: SearchViewModel
    @State private var query = ""
    private let service: WeatherServicing

    init(service: WeatherServicing) {
        self.service = service
        _viewModel = State(initialValue: SearchViewModel(service: service))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Breeze")
                .searchable(text: $query, prompt: "Search for a city")
                .onChange(of: query) { _, newValue in
                    viewModel.search(query: newValue)
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            ContentUnavailableView(
                "Find the weather anywhere",
                systemImage: "magnifyingglass",
                description: Text("Search for a city to see current conditions and a 7-day forecast.")
            )
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .empty:
            ContentUnavailableView.search
        case .failed(let message):
            ContentUnavailableView(
                "Something went wrong",
                systemImage: "exclamationmark.triangle",
                description: Text(message)
            )
        case .loaded(let locations):
            List(locations) { location in
                NavigationLink {
                    WeatherView(location: location, service: service)
                } label: {
                    LocationRow(location: location)
                }
            }
            .listStyle(.plain)
        }
    }
}

private struct LocationRow: View {
    let location: GeoLocation

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(location.name)
                .font(.headline)
            if !location.subtitle.isEmpty {
                Text(location.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    SearchView(service: MockWeatherService())
        .environment(FavoritesStore(defaults: UserDefaults(suiteName: "preview")!))
}
