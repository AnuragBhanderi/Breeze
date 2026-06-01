import XCTest
@testable import Breeze

final class SearchViewModelTests: XCTestCase {

    @MainActor
    func testSearchFiltersMatchingLocations() async throws {
        let service = MockWeatherService()
        let viewModel = SearchViewModel(service: service)

        viewModel.search(query: "San Diego")

        // Wait past the 300ms debounce for the search task to finish.
        try await Task.sleep(for: .milliseconds(600))

        guard case .loaded(let results) = viewModel.state else {
            return XCTFail("Expected .loaded, got \(viewModel.state)")
        }
        XCTAssertTrue(results.contains { $0.name == "San Diego" })
    }

    @MainActor
    func testShortQueryStaysIdle() {
        let service = MockWeatherService()
        let viewModel = SearchViewModel(service: service)

        viewModel.search(query: "a")

        XCTAssertEqual(viewModel.state, .idle)
    }
}
