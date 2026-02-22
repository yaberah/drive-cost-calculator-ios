import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @StateObject private var locationManager = LocationManager()
    @StateObject private var recordingManager: DriveRecordingManager

    @Query(sort: \DriveRecord.startTime, order: .reverse)
    private var recentRecords: [DriveRecord]

    @Query(filter: #Predicate<VehicleProfile> { $0.isDefault == true })
    private var defaultVehicles: [VehicleProfile]

    @State private var showPermissionAlert = false

    init() {
        let locManager = LocationManager()
        _locationManager = StateObject(wrappedValue: locManager)
        _recordingManager = StateObject(wrappedValue: DriveRecordingManager(locationManager: locManager))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if recordingManager.isRecording {
                    RecordingView(recordingManager: recordingManager)
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            startRecordingSection
                            recentDriveSection
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("旅程コスト")
            .onAppear {
                recordingManager.setModelContext(modelContext)
            }
            .alert("位置情報の許可が必要です", isPresented: $showPermissionAlert) {
                Button("設定を開く") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("ドライブの記録には位置情報の許可が必要です。設定から位置情報を「使用中のみ許可」に変更してください。")
            }
        }
    }

    // MARK: - Start Recording Section

    private var startRecordingSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "car.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.blue)

            Text("ドライブを記録")
                .font(.title2)
                .fontWeight(.bold)

            Text("記録を開始すると、走行経路をバックグラウンドで自動追跡します")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button(action: startRecording) {
                HStack {
                    Image(systemName: "record.circle")
                    Text("記録開始")
                        .fontWeight(.semibold)
                }
                .font(.title3)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(.blue)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 20)

            if let lastRecord = recentRecords.first {
                VStack(spacing: 4) {
                    Text("最後の記録")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    Text(lastRecordDateText(lastRecord))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 32)
    }

    // MARK: - Recent Drives Section

    private var recentDriveSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !recentRecords.isEmpty {
                Text("最近のドライブ")
                    .font(.headline)

                ForEach(recentRecords.prefix(5)) { record in
                    NavigationLink(destination: DriveDetailView(record: record)) {
                        DriveRecordCard(record: record)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Actions

    private func startRecording() {
        guard locationManager.authorizationStatus == .authorizedWhenInUse ||
              locationManager.authorizationStatus == .authorizedAlways else {
            if locationManager.authorizationStatus == .notDetermined {
                locationManager.requestPermission()
            } else {
                showPermissionAlert = true
            }
            return
        }

        guard let vehicle = defaultVehicles.first else { return }
        recordingManager.startRecording(vehicleProfile: vehicle)
        appState.isRecording = true
    }

    private func lastRecordDateText(_ record: DriveRecord) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: record.startTime, relativeTo: Date())
    }
}
