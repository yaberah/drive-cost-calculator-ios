import SwiftUI

struct RecordingView: View {
    @ObservedObject var recordingManager: DriveRecordingManager
    @EnvironmentObject var appState: AppState
    @State private var showStopConfirmation = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // 記録中インジケーター
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(.red.opacity(0.1))
                        .frame(width: 120, height: 120)

                    Circle()
                        .fill(.red.opacity(0.2))
                        .frame(width: 90, height: 90)

                    Image(systemName: "record.circle")
                        .font(.system(size: 44))
                        .foregroundStyle(.red)
                        .symbolEffect(.pulse, isActive: true)
                }

                Text("記録中")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.red)
            }

            // 統計情報
            VStack(spacing: 20) {
                StatRow(icon: "clock.fill", label: "経過時間", value: elapsedTimeText)
                StatRow(icon: "road.lanes", label: "走行距離", value: distanceText)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal)

            Text("5分以上停止すると自動で記録が終了します")
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer()

            // 記録終了ボタン
            Button(action: { showStopConfirmation = true }) {
                HStack {
                    Image(systemName: "stop.circle.fill")
                    Text("記録終了")
                        .fontWeight(.semibold)
                }
                .font(.title3)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(.red)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 32)
        }
        .confirmationDialog("記録を終了しますか？", isPresented: $showStopConfirmation) {
            Button("記録終了", role: .destructive) {
                stopRecording()
            }
            Button("キャンセル", role: .cancel) {}
        }
    }

    private var elapsedTimeText: String {
        let totalSeconds = Int(recordingManager.elapsedTime)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private var distanceText: String {
        let km = recordingManager.currentDistanceMeters / 1000.0
        return String(format: "%.1f km", km)
    }

    private func stopRecording() {
        recordingManager.stopRecording()
        appState.isRecording = false
    }
}

struct StatRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 24)

            Text(label)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
                .monospacedDigit()
        }
    }
}
