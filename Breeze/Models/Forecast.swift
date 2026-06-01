import Foundation

/// Domain model for a location's weather. Decoupled from the API's JSON shape
/// so the views never touch raw arrays or snake_case keys.
struct Forecast: Sendable, Equatable {
    let current: CurrentWeather
    let daily: [DailyWeather]
}

struct CurrentWeather: Sendable, Equatable {
    let temperature: Double
    let apparentTemperature: Double
    let humidity: Int
    let windSpeed: Double
    let code: WeatherCode
}

struct DailyWeather: Sendable, Equatable, Identifiable {
    let date: Date
    let code: WeatherCode
    let maxTemp: Double
    let minTemp: Double

    var id: Date { date }
}

// MARK: - Mapping from the network DTO

extension Forecast {
    init(dto: ForecastDTO) {
        self.current = CurrentWeather(
            temperature: dto.current.temperature_2m,
            apparentTemperature: dto.current.apparent_temperature,
            humidity: dto.current.relative_humidity_2m,
            windSpeed: dto.current.wind_speed_10m,
            code: WeatherCode(raw: dto.current.weather_code)
        )

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"

        let d = dto.daily
        let count = min(d.time.count, d.weather_code.count,
                        d.temperature_2m_max.count, d.temperature_2m_min.count)
        var days: [DailyWeather] = []
        for i in 0..<count {
            guard let date = formatter.date(from: d.time[i]) else { continue }
            days.append(DailyWeather(
                date: date,
                code: WeatherCode(raw: d.weather_code[i]),
                maxTemp: d.temperature_2m_max[i],
                minTemp: d.temperature_2m_min[i]
            ))
        }
        self.daily = days
    }
}

// MARK: - Sample data (previews & tests)

extension Forecast {
    static let sample: Forecast = {
        let codes: [Int] = [0, 2, 3, 61, 80, 1, 45]
        let now: Date = Date()
        var days: [DailyWeather] = []
        for i in 0..<7 {
            let offset: TimeInterval = TimeInterval(i) * 86_400
            let day = DailyWeather(
                date: now.addingTimeInterval(offset),
                code: WeatherCode(raw: codes[i]),
                maxTemp: Double(72 + i),
                minTemp: Double(55 + i)
            )
            days.append(day)
        }
        let current = CurrentWeather(
            temperature: 68,
            apparentTemperature: 66,
            humidity: 72,
            windSpeed: 8,
            code: WeatherCode(raw: 2)
        )
        return Forecast(current: current, daily: days)
    }()
}
