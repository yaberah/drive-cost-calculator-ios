import SwiftUI
import SwiftData

struct HistoryListView: View {
    @Query(sort: \DriveRecord.startTime, order: .reverse)
    private var records: [DriveRecord]

    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    emptyState
                } else {
                    recordsList
                }
            }
            .navigationTitle("履歴")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)

            Text("まだドライブ記録がありません")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("ホーム画面の「記録開始」ボタンから\nドライブを記録しましょう")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private var recordsList: some View {
        List {
            ForEach(groupedByMonth, id: \.key) { month, monthRecords in
                Section(header: Text(month)) {
                    ForEach(monthRecords) { record in
                        NavigationLink(destination: DriveDetailView(record: record)) {
                            DriveRecordRow(record: record)
                        }
                    }
                    .onDelete { indexSet in
                        deleteRecords(at: indexSet, in: monthRecords)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var groupedByMonth: [(key: String, value: [DriveRecord])] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy年M月"

        let grouped = Dictionary(grouping: records) { record in
            formatter.string(from: record.startTime)
        }

        return grouped.sorted { $0.key > $1.key }
    }

    @Environment(\.modelContext) private var modelContext

    private func deleteRecords(at offsets: IndexSet, in monthRecords: [DriveRecord]) {
        for index in offsets {
            let record = monthRecords[index]
            modelContext.delete(record)
        }
        try? modelContext.save()
    }
}

struct DriveRecordRow: View {
    let record: DriveRecord

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(dateText)
                    .font(.subheadline)
                    .fontWeight(.medium)

                HStack(spacing: 8) {
                    Text(String(format: "%.1f km", record.totalDistanceKm))
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(record.durationText)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if record.isHighwayUsed {
                        Text("高速")
                            .font(.caption2)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.blue)
                            .clipShape(Capsule())
                    }
                }
            }

            Spacer()

            CurrencyText(amount: record.totalCost, style: .small)
        }
        .padding(.vertical, 4)
    }

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "M/d（E）HH:mm"
        return formatter.string(from: record.startTime)
    }
}
