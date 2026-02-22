import SwiftUI

struct DriveRecordCard: View {
    let record: DriveRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(dateText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text(timeRangeText)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }

                Spacer()

                CurrencyText(amount: record.totalCost, style: .medium)
                    .foregroundStyle(.primary)
            }

            Divider()

            HStack(spacing: 16) {
                Label(distanceText, systemImage: "road.lanes")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Label(record.durationText, systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if record.isHighwayUsed {
                    Label("高速利用", systemImage: "car.fill")
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
            }

            if record.isHighwayUsed {
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Text("高速")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        CurrencyText(amount: record.tollCost, style: .small)
                            .foregroundStyle(.blue)
                    }

                    HStack(spacing: 4) {
                        Text("ガソリン")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        CurrencyText(amount: record.gasCost, style: .small)
                            .foregroundStyle(.orange)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "M月d日（E）"
        return formatter.string(from: record.startTime)
    }

    private var timeRangeText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "HH:mm"
        let start = formatter.string(from: record.startTime)
        if let endTime = record.endTime {
            let end = formatter.string(from: endTime)
            return "\(start) → \(end)"
        }
        return "\(start) → --:--"
    }

    private var distanceText: String {
        String(format: "%.1f km", record.totalDistanceKm)
    }
}
