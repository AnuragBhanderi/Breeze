import SwiftUI

struct FavoritesView: View {
    @Environment(FavoritesStore.self) private var favorites
    @State private var viewModel: FavoritesViewModel
    private let service: WeatherServicing

    init(service: WeatherServicing) {
        self.service = service
        _viewModel = State(initialValue: FavoritesViewModel(service: service))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("My Cities")
        }
        // Reloads whenever the favorites set changes (add/remove).
        .task(id: favorites.locations) {
            await viewModel.load(locations: favorites.locations)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded(let items) where items.isEmpty:
            ContentUnavailableView(
                "No cities yet",
                systemImage: "star",
                description: Text("Search for a city and tap the star to pin it here.")
            )
        case .loaded(let items):
            List {
                ForEach(items) { item in
                    NavigationLink {
                        WeatherView(location: item.location, service: service)
                    } label: {
                        FavoriteRow(item: item)
                    }
                }
                .onDelete { offsets in
                    for index in offsets {
                        favorites.toggle(items[index].location)
                    }
                }
            }
        }
    }
}

private struct FavoriteRow: View {
    let item: FavoritesViewModel.Item

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.location.name).font(.headline)
                if !item.location.subtitle.isEmpty {
                    Text(item.location.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let current = item.current {
                Image(systemName: current.code.systemImage)
                    .symbolRenderingMode(.multicolor)
                Text("\(Int(current.temperature.rounded()))°")
                    .font(.title3)
                    .monospacedDigit()
            } else {
                Text("—").foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    FavoritesView(service: MockWeatherService())
        .environment({
            let store = FavoritesStore(defaults: UserDefaults(suiteName: "preview")!)
            store.toggle(.sample)
            return store
        }())
}
