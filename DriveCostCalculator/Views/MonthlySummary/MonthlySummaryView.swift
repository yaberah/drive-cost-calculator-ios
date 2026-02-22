import SwiftUI
import SwiftData

struct MonthlySummaryView: View {
    @Query(sort: \DriveRecord.startTime, order: .reverse)
    private var allRecords: [DriveRecord]

    @State private var selectedMonth = Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    monthSelector
                    summaryCards
                    comparisonSection
                }
                .padding()
            }
            .navigationTitle("月次サマリー")
        }
    }

    // MARK: - Month Selector

    private var monthSelector: some View {
        HStack {
            Button(action: previousMonth) {
                Image(systemName: "chevron.left")
                    .font(.title3)
            }

            Spacer()

            Text(monthText)
                .font(.title2)
                .fontWeight(.bold)

            Spacer()

            Button(action: nextMonth) {
                Image(systemName: "chevron.right")
                    .font(.title3)
            }
            .disabled(isCurrentMonth)
        }
        .padding(.horizontal)
    }

    // MARK: - Summary Cards

    private var summaryCards: some View {
        VStack(spacing: 12) {
            // 総コスト
            VStack(spacing: 8) {
                Text("今月の交通費合計")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                CurrencyText(amount: currentMonthData.totalCost, style: .large)

                Text("\(currentMonthData.driveCount)回のドライブ")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 内訳
            HStack(spacing: 12) {
                SummaryCard(
                    title: "高速料金",
                    amount: currentMonthData.tollCost,
                    icon: "road.lanes",
                    color: .blue
                )

                SummaryCard(
                    title: "ガソリン代",
                    amount: currentMonthData.gasCost,
                    icon: "fuelpump.fill",
                    color: .orange
                )
            }

            HStack(spacing: 12) {
                SummaryCard(
                    title: "総走行距離",
                    value: String(format: "%.0f km", currentMonthData.totalDistanceKm),
                    icon: "speedometer",
                    color: .green
                )

                SummaryCard(
                    title: "ドライブ回数",
                    value: "\(currentMonthData.driveCount)回",
                    icon: "car.fill",
                    color: .purple
                )
            }
        }
    }

    // MARK: - Comparison Section

    private var comparisonSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("前月比")
                .font(.headline)

            let previous = previousMonthData
            let current = currentMonthData

            ComparisonRow(
                label: "交通費合計",
                current: current.totalCost,
                previous: previous.totalCost
            )
            ComparisonRow(
                label: "高速料金",
                current: current.tollCost,
                previous: previous.tollCost
            )
            ComparisonRow(
                label: "ガソリン代",
                current: current.gasCost,
                previous: previous.gasCost
            )
            ComparisonRow(
                label: "走行距離",
                current: current.totalDistanceKm,
                previous: previous.totalDistanceKm,
                unit: "km"
            )
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Data

    private struct MonthData {
        let driveCount: Int
        let totalCost: Double
        let tollCost: Double
        let gasCost: Double
        let totalDistanceKm: Double
    }

    private var currentMonthData: MonthData {
        dataForMonth(selectedMonth)
    }

    private var previousMonthData: MonthData {
        let calendar = Calendar.current
        let prevMonth = calendar.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
        return dataForMonth(prevMonth)
    }

    private func dataForMonth(_ date: Date) -> MonthData {
        let calendar = Calendar.current
        let records = allRecords.filter {
            calendar.isDate($0.startTime, equalTo: date, toGranularity: .month)
        }
        return MonthData(
            driveCount: records.count,
            totalCost: records.reduce(0) { $0 + $1.totalCost },
            tollCost: records.reduce(0) { $0 + $1.tollCost },
            gasCost: records.reduce(0) { $0 + $1.gasCost },
            totalDistanceKm: records.reduce(0) { $0 + $1.totalDistanceKm }
        )
    }

    // MARK: - Navigation

    private func previousMonth() {
        let calendar = Calendar.current
        if let prev = calendar.date(byAdding: .month, value: -1, to: selectedMonth) {
            selectedMonth = prev
        }
    }

    private func nextMonth() {
        let calendar = Calendar.current
        if let next = calendar.date(byAdding: .month, value: 1, to: selectedMonth) {
            selectedMonth = next
        }
    }

    private var isCurrentMonth: Bool {
        Calendar.current.isDate(selectedMonth, equalTo: Date(), toGranularity: .month)
    }

    private var monthText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: selectedMonth)
    }
}

// MARK: - Sub Components

struct SummaryCard: View {
    let title: String
    var amount: Double?
    var value: String?
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let amount = amount {
                CurrencyText(amount: amount, style: .small)
            } else if let value = value {
                Text(value)
                    .font(.system(size: 16, design: .rounded))
                    .fontWeight(.medium)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct ComparisonRow: View {
    let label: String
    let current: Double
    let previous: Double
    var unit: String = "¥"

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)

            Spacer()

            if previous > 0 {
                let diff = current - previous
                let percentage = (diff / previous) * 100

                HStack(spacing: 4) {
                    if unit == "¥" {
                        CurrencyText(amount: current, style: .small)
                    } else {
                        Text(String(format: "%.0f %@", current, unit))
                            .fontWeight(.medium)
                    }

                    Text(String(format: "%+.0f%%", percentage))
                        .font(.caption)
                        .foregroundStyle(diff > 0 ? .red : .green)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background((diff > 0 ? Color.red : Color.green).opacity(0.1))
                        .clipShape(Capsule())
                }
            } else {
                if unit == "¥" {
                    CurrencyText(amount: current, style: .small)
                } else {
                    Text(String(format: "%.0f %@", current, unit))
                        .fontWeight(.medium)
                }
            }
        }
    }
}
