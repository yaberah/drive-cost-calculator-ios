import SwiftUI
import MapKit

struct DriveDetailView: View {
    let record: DriveRecord

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 地図
                mapSection

                // コスト概要
                costSummarySection

                // 詳細情報
                detailSection

                // 高速区間
                if !record.tollSections.isEmpty {
                    tollSectionsSection
                }
            }
            .padding()
        }
        .navigationTitle("ドライブ詳細")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Map Section

    private var mapSection: some View {
        Map {
            // 走行経路のポリライン
            if record.gpsPoints.count >= 2 {
                let sortedPoints = record.gpsPoints.sorted { $0.timestamp < $1.timestamp }
                let coordinates = sortedPoints.map { $0.coordinate }
                MapPolyline(coordinates: coordinates)
                    .stroke(.blue, lineWidth: 4)

                // 高速区間をハイライト
                ForEach(record.tollSections) { section in
                    let highwayPoints = sortedPoints.filter {
                        $0.timestamp >= section.entryTime && $0.timestamp <= section.exitTime
                    }
                    if highwayPoints.count >= 2 {
                        MapPolyline(coordinates: highwayPoints.map { $0.coordinate })
                            .stroke(.orange, lineWidth: 6)
                    }
                }

                // 開始・終了マーカー
                if let first = sortedPoints.first {
                    Annotation("出発", coordinate: first.coordinate) {
                        Image(systemName: "flag.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.green)
                    }
                }
                if let last = sortedPoints.last {
                    Annotation("到着", coordinate: last.coordinate) {
                        Image(systemName: "flag.checkered.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.red)
                    }
                }
            }
        }
        .frame(height: 250)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Cost Summary

    private var costSummarySection: some View {
        VStack(spacing: 12) {
            Text("合計コスト")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            CurrencyText(amount: record.totalCost, style: .large)

            HStack(spacing: 24) {
                VStack(spacing: 4) {
                    Text("高速料金")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    CurrencyText(amount: record.tollCost, style: .medium)
                        .foregroundStyle(.blue)
                }

                Rectangle()
                    .fill(Color.secondary.opacity(0.3))
                    .frame(width: 1, height: 40)

                VStack(spacing: 4) {
                    Text("ガソリン代")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    CurrencyText(amount: record.gasCost, style: .medium)
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Detail Section

    private var detailSection: some View {
        VStack(spacing: 12) {
            DetailRow(label: "走行距離", value: String(format: "%.1f km", record.totalDistanceKm))
            DetailRow(label: "走行時間", value: record.durationText)
            DetailRow(label: "日時", value: dateTimeText)
            DetailRow(label: "車種", value: record.vehicleClass.rawValue)
            DetailRow(label: "燃費", value: String(format: "%.1f km/L", record.fuelEfficiency))
            DetailRow(label: "ガソリン単価", value: "¥\(Int(record.gasPricePerLiter))/L")
            DetailRow(label: "ETC", value: record.hasETC ? "利用" : "未利用")
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Toll Sections

    private var tollSectionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("高速道路区間")
                .font(.headline)

            ForEach(record.tollSections) { section in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("\(section.entryICName) → \(section.exitICName)")
                                .font(.subheadline)
                                .fontWeight(.medium)

                            if section.discountType != "none" {
                                Text(section.discountType)
                                    .font(.caption)
                                    .foregroundStyle(.green)
                            }
                        }

                        Spacer()

                        VStack(alignment: .trailing) {
                            CurrencyText(amount: section.finalToll, style: .small)
                                .fontWeight(.semibold)

                            if section.discountAmount > 0 {
                                Text("-¥\(Int(section.discountAmount))")
                                    .font(.caption)
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                }
                .padding()
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var dateTimeText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy年M月d日（E）HH:mm"
        return formatter.string(from: record.startTime)
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}
