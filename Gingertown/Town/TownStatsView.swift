import SwiftUI
import Charts

struct TownStatsView: View {
    @EnvironmentObject var store: TownStore

    private struct Point: Identifiable {
        let id = UUID()
        let day: String
        let value: Double
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                chartCard(title: "Focus minutes", color: .candyRed,
                          points: Day.last(7).map { Point(day: Day.weekday($0), value: Double(store.focusMinutes(on: $0))) },
                          total: "\(Day.last(7).reduce(0) { $0 + store.focusMinutes(on: $1) }) min")
                chartCard(title: "Words reviewed", color: .candyPink,
                          points: Day.last(7).map { Point(day: Day.weekday($0), value: Double(store.reviews(on: $0))) },
                          total: "\(Day.last(7).reduce(0) { $0 + store.reviews(on: $1) }) reviews")
                chartCard(title: "Money spent", color: .gumdrop,
                          points: Day.last(7).map { Point(day: Day.weekday($0), value: store.spent(on: $0)) },
                          total: store.money(Day.last(7).reduce(0.0) { $0 + store.spent(on: $1) }))
            }
            .padding(18)
        }
        .gtScreen()
        .navigationTitle("Town report")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func chartCard(title: String, color: Color, points: [Point], total: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                GTHeader(title: title)
                Text(total)
                    .font(.ui(14, .heavy))
                    .foregroundColor(color)
            }
            Chart(points) { p in
                BarMark(x: .value("Day", p.day), y: .value(title, p.value))
                    .foregroundStyle(color.gradient)
                    .cornerRadius(5)
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisGridLine().foregroundStyle(Color.icing.opacity(0.1))
                    AxisValueLabel().foregroundStyle(Color.icingDim)
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel().foregroundStyle(Color.icingDim)
                }
            }
            .frame(height: 160)
        }
        .darkCard()
    }
}
