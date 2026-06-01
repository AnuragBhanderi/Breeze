# Breeze 🌤️

A small, focused SwiftUI weather app. Search for any city and see current
conditions plus a 7-day forecast, powered by the free, key-less
[Open-Meteo](https://open-meteo.com) APIs.

Built as a deliberate study in the iOS fundamentals that production teams test
for: **structured concurrency, dependency injection, MVVM, and testability.**

## Features

- 🔍 City search with debounce + request cancellation (latest keystroke wins)
- 🌡️ Current temperature, "feels like", humidity, and wind
- 📅 7-day forecast with WMO weather-code → SF Symbol mapping
- 🍃 Air-quality (US AQI) loaded **in parallel** with the forecast

## Architecture

```
Views (SwiftUI)  ──▶  ViewModels (@Observable, @MainActor)  ──▶  WeatherServicing (protocol)
                                                                   ├── OpenMeteoService (live, URLSession)
                                                                   └── MockWeatherService (previews + tests)
```

**Why it's built this way:**

- **Dependency injection.** View models depend on the `WeatherServicing`
  *protocol*, never a concrete type. The live app injects `OpenMeteoService`;
  previews and unit tests inject `MockWeatherService`. No networking in tests.
- **Structured concurrency.** `WeatherViewModel.load()` fetches the forecast and
  air quality concurrently with `async let`. The forecast is required (it throws
  to a failure state); air quality is best-effort (`try?`) so a partial outage
  never blanks the screen.
- **Cancellation.** `SearchViewModel` cancels the in-flight request on every
  keystroke and debounces before hitting the network.
- **Swift 6, strict concurrency.** Compiles clean under
  `SWIFT_STRICT_CONCURRENCY = complete`. Models are `Sendable`; view models are
  `@MainActor`.
- **DTO boundary.** Raw snake_case JSON DTOs never leak past the service layer —
  views only ever see clean domain models.

## Running it

The Xcode project is generated from `project.yml` with
[XcodeGen](https://github.com/yonyz/XcodeGen) (so the `.xcodeproj` stays out of
git and merge conflicts disappear).

```bash
brew install xcodegen   # one time
xcodegen generate       # creates Breeze.xcodeproj
open Breeze.xcodeproj    # then ⌘R to run, ⌘U to test
```

Or from the command line:

```bash
xcodebuild -scheme Breeze -destination 'platform=iOS Simulator,name=iPhone 16' test
```

## Tests

`BreezeTests/` covers the view-model logic against the mock service:

- forecast + air quality load into `.loaded`
- a failing air-quality call still loads the forecast (best-effort contract)
- a failing forecast call goes to `.failed`
- search filters results and ignores too-short queries

## Tech

Swift 6 · SwiftUI · async/await · `@Observable` · URLSession · XCTest · XcodeGen
