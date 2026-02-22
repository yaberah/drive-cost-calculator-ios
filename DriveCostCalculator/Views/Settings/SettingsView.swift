import SwiftUI
import SwiftData

struct SettingsView: View {
    @Query(filter: #Predicate<VehicleProfile> { $0.isDefault == true })
    private var defaultVehicles: [VehicleProfile]

    @Environment(\.modelContext) private var modelContext

    @State private var vehicleClass: VehicleClass = .standard
    @State private var fuelEfficiency: String = "15.0"
    @State private var fuelType: FuelType = .regular
    @State private var gasPrice: String = "170"
    @State private var hasETC: Bool = true
    @State private var showSavedAlert = false
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                vehicleSection
                fuelSection
                etcSection
                dataSection
            }
            .navigationTitle("設定")
            .onAppear(perform: loadCurrentSettings)
            .alert("保存しました", isPresented: $showSavedAlert) {
                Button("OK") {}
            }
            .confirmationDialog(
                "全てのドライブ履歴を削除しますか？",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("全削除", role: .destructive) {
                    deleteAllRecords()
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("この操作は取り消せません。")
            }
        }
    }

    // MARK: - Vehicle Section

    private var vehicleSection: some View {
        Section("車両情報") {
            Picker("車種区分", selection: $vehicleClass) {
                ForEach(VehicleClass.allCases, id: \.self) { vc in
                    Text(vc.rawValue).tag(vc)
                }
            }
        }
    }

    // MARK: - Fuel Section

    private var fuelSection: some View {
        Section("燃料") {
            Picker("燃料タイプ", selection: $fuelType) {
                ForEach(FuelType.allCases, id: \.self) { ft in
                    Text(ft.rawValue).tag(ft)
                }
            }

            HStack {
                Text("燃費")
                Spacer()
                TextField("km/L", text: $fuelEfficiency)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text("km/L")
                    .foregroundStyle(.secondary)
            }

            HStack {
                Text("ガソリン単価")
                Spacer()
                TextField("円/L", text: $gasPrice)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text("円/L")
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("参考：全国平均価格")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("レギュラー ¥170 / ハイオク ¥181 / 軽油 ¥148")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Button("保存") {
                saveSettings()
            }
        }
    }

    // MARK: - ETC Section

    private var etcSection: some View {
        Section("ETC") {
            Toggle("ETCを利用する", isOn: $hasETC)

            if hasETC {
                VStack(alignment: .leading, spacing: 4) {
                    Text("ETC割引が自動適用されます")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("深夜割引（30%）・休日割引（30%）・平日朝夕割引（最大30%）")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }

    // MARK: - Data Section

    private var dataSection: some View {
        Section("データ管理") {
            Button("全履歴を削除", role: .destructive) {
                showDeleteConfirmation = true
            }
        }
    }

    // MARK: - Actions

    private func loadCurrentSettings() {
        guard let vehicle = defaultVehicles.first else { return }
        vehicleClass = vehicle.vehicleClass
        fuelEfficiency = String(format: "%.1f", vehicle.fuelEfficiency)
        fuelType = vehicle.fuelType
        gasPrice = String(Int(vehicle.gasPricePerLiter))
        hasETC = vehicle.hasETC
    }

    private func saveSettings() {
        let vehicle: VehicleProfile
        if let existing = defaultVehicles.first {
            vehicle = existing
        } else {
            vehicle = VehicleProfile()
            modelContext.insert(vehicle)
        }

        vehicle.vehicleClass = vehicleClass
        vehicle.fuelEfficiency = Double(fuelEfficiency) ?? 15.0
        vehicle.fuelType = fuelType
        vehicle.gasPricePerLiter = Double(gasPrice) ?? 170.0
        vehicle.hasETC = hasETC

        try? modelContext.save()
        showSavedAlert = true
    }

    private func deleteAllRecords() {
        do {
            try modelContext.delete(model: DriveRecord.self)
            try modelContext.save()
        } catch {
            print("Failed to delete records: \(error)")
        }
    }
}
