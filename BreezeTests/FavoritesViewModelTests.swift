import XCTest
@testable import Breeze

final class FavoritesViewModelTests: XCTestCase {

    @MainActor
    func testLoadsAllFavoritesAndPreservesOrder() async {
        let service = MockWeatherService()
        let viewModel = FavoritesViewModel(service: service)
        let locations = GeoLocation.sampleList  // 4 cities

        await viewModel.load(locations: locations)

        guard case .loaded(let items) = viewModel.state else {
            return XCTFail("Expected .loaded, got \(viewModel.state)")
        }
        XCTAssertEqual(items.count, 4)
        // Task group returns out of order; the view model restores input order.
        XCTAssertEqual(items.map(\.id), locations.map(\.id))
        XCTAssertTrue(items.allSatisfy { $0.current != nil })
    }

    @MainActor
    func testEmptyFavoritesLoadsEmptyState() async {
        let viewModel = FavoritesViewModel(service: MockWeatherService())

        await viewModel.load(locations: [])

        XCTAssertEqual(viewModel.state, .loaded([]))
    }

    /// One failing city must not break the others — it just has a nil reading.
    @MainActor
    func testFailingServiceYieldsItemsWithNilCurrent() async {
        let service = MockWeatherService(failForecast: true)
        let viewModel = FavoritesViewModel(service: service)

        await viewModel.load(locations: GeoLocation.sampleList)

        guard case .loaded(let items) = viewModel.state else {
            return XCTFail("Expected .loaded, got \(viewModel.state)")
        }
        XCTAssertEqual(items.count, 4)
        XCTAssertTrue(items.allSatisfy { $0.current == nil })
    }
}
