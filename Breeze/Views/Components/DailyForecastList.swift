import SwiftUI

struct DailyForecastList: View {
    let days: [DailyWeather]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("7-Day Forecast")
                .font(.headline)
                .padding(.bottom, 8)

            ForEach(days) { day in
                DailyForecastRow(day: day)
                if day.id != days.last?.id {
                    Divider()
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 24))
    }
}

private struct DailyForecastRow: View {
    let day: DailyWeather

    private var dayLabel: String {
        Calendar.current.isDateInToday(day.date)
            ? "Today"
            : day.date.formatted(.dateTime.weekday(.wide))
    }

    var body: some View {
        HStack {
            Text(dayLabel)
                .frame(width: 110, alignment: .leading)
            Image(systemName: day.code.systemImage)
                .symbolRenderingMode(.multicolor)
                .frame(width: 32)
            Spacer()
            Text("\(Int(day.minTemp.rounded()))°")
                .foregroundStyle(.secondary)
            Text("\(Int(day.maxTemp.rounded()))°")
                .bold()
                .frame(width: 44, alignment: .trailing)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    DailyForecastList(days: Forecast.sample.daily)
        .padding()
}
