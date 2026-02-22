import Foundation
import Combine

@MainActor
class AppState: ObservableObject {
    @Published var isRecording = false
    @Published var currentRecordingStartTime: Date?
    @Published var currentDistance: Double = 0 // meters
    @Published var activeRecordId: UUID?

    var elapsedTime: TimeInterval {
        guard let start = currentRecordingStartTime else { return 0 }
        return Date().timeIntervalSince(start)
    }
}
