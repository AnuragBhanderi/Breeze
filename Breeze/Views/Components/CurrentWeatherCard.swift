import SwiftUI

struct CurrentWeatherCard: View {
    let current: CurrentWeather
    let airQuality: AirQuality?

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: current.code.systemImage)
                .symbolRenderingMode(.multicolor)
                .font(.system(size: 64))

            Text("\(Int(current.temperature.rounded()))°")
                .font(.system(size: 72, weight: .thin))

            Text(current.code.description)
                .font(.title3)
                .foregroundStyle(.secondary)

            HStack(spacing: 28) {
                Metric(title: "Feels like", value: "\(Int(current.apparentTemperature.rounded()))°")
                Metric(title: "Humidity", value: "\(current.humidity)%")
                Metric(title: "Wind", value: "\(Int(current.windSpeed.rounded())) mph")
            }
            .padding(.top, 4)

            if let airQuality {
                Label("Air quality: \(airQuality.category) (AQI \(airQuality.usAQI))",
                      systemImage: "aqi.medium")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 24))
    }
}

private struct Metric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.headline)
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
    }
}

#Preview {
    CurrentWeatherCard(current: Forecast.sample.current, airQuality: AirQuality(usAQI: 42))
        .padding()
}
