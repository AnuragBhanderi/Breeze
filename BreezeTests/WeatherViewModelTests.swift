import XCTest
@testable import Breeze

final class WeatherViewModelTests: XCTestCase {

    @MainActor
    func testLoadSuccessPopulatesForecastAndAirQuality() async {
        let service = MockWeatherService()
        let viewModel = WeatherViewModel(location: .sample, service: service)

        await viewModel.load()

        guard case .loaded(let forecast, let airQuality) = viewModel.state else {
            return XCTFail("Expected .loaded, got \(viewModel.state)")
        }
        XCTAssertEqual(forecast.daily.count, 7)
        XCTAssertEqual(airQuality?.usAQI, 42)
    }

    /// The structured-concurrency contract: a failing air-quality call must NOT
    /// fail the whole screen — the forecast still loads, AQI is just nil.
    @MainActor
    func testAirQualityFailureStillLoadsForecast() async {
        let service = MockWeatherService(airQuality: nil)
        let viewModel = WeatherViewModel(location: .sample, service: service)

        await viewModel.load()

        guard case .loaded(_, let airQuality) = viewModel.state else {
            return XCTFail("Expected .loaded, got \(viewModel.state)")
        }
        XCTAssertNil(airQuality)
    }

    /// The forecast IS required: if it fails, the screen goes to .failed.
    @MainActor
    func testForecastFailureSetsFailedState() async {
        let service = MockWeatherService(failForecast: true)
        let viewModel = WeatherViewModel(location: .sample, service: service)

        await viewModel.load()

        guard case .failed = viewModel.state else {
            return XCTFail("Expected .failed, got \(viewModel.state)")
        }
    }
}
