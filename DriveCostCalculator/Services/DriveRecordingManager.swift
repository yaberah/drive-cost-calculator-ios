import Foundation
import CoreLocation
import SwiftData
import Combine

@MainActor
class DriveRecordingManager: ObservableObject {
    @Published var isRecording = false
    @Published var currentRecord: DriveRecord?
    @Published var elapsedTime: TimeInterval = 0
    @Published var currentDistanceMeters: Double = 0

    private let locationManager: LocationManager
    private var modelContext: ModelContext?
    private var gpsPoints: [GPSPoint] = []
    private var lastLocation: CLLocation?
    private var lastMovementTime: Date?
    private var timer: Timer?
    private var autoStopSeconds: TimeInterval = 300 // 5分

    private let highwayDetector = HighwayDetector()
    private let tollCalculator = TollCalculator()
    private let gasCostCalculator = GasCostCalculator()
    private let notificationManager = NotificationManager()

    init(locationManager: LocationManager) {
        self.locationManager = locationManager
        setupLocationCallback()
    }

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    // MARK: - Recording Control

    func startRecording(vehicleProfile: VehicleProfile) {
        guard !isRecording else { return }

        let record = DriveRecord(
            startTime: Date(),
            vehicleClass: vehicleProfile.vehicleClass,
            fuelEfficiency: vehicleProfile.fuelEfficiency,
            gasPricePerLiter: vehicleProfile.gasPricePerLiter,
            hasETC: vehicleProfile.hasETC
        )

        modelContext?.insert(record)
        currentRecord = record
        gpsPoints = []
        lastLocation = nil
        lastMovementTime = Date()
        currentDistanceMeters = 0
        elapsedTime = 0
        isRecording = true

        locationManager.startTracking()
        startTimer()
    }

    func stopRecording() {
        guard isRecording, let record = currentRecord else { return }

        isRecording = false
        locationManager.stopTracking()
        stopTimer()

        record.endTime = Date()
        record.totalDistanceMeters = currentDistanceMeters

        // GPSポイントをレコードに関連付け
        for point in gpsPoints {
            point.driveRecord = record
            record.gpsPoints.append(point)
        }

        // 高速道路区間を検出
        let detectedSections = highwayDetector.detectHighwaySections(from: gpsPoints)

        // 料金計算
        for section in detectedSections {
            let toll = tollCalculator.calculateToll(for: section, vehicleClass: record.vehicleClass, hasETC: record.hasETC)
            let tollSection = TollSection(
                entryICId: section.entryIC.id,
                entryICName: section.entryIC.name,
                exitICId: section.exitIC.id,
                exitICName: section.exitIC.name,
                entryTime: section.entryTime,
                exitTime: section.exitTime,
                baseToll: toll.baseToll,
                discountAmount: toll.discountAmount,
                discountType: toll.discountType.rawValue,
                finalToll: toll.finalToll
            )
            tollSection.driveRecord = record
            record.tollSections.append(tollSection)
            modelContext?.insert(tollSection)
        }

        record.tollCost = record.tollSections.reduce(0) { $0 + $1.finalToll }
        record.isHighwayUsed = !record.tollSections.isEmpty

        // ガソリン代計算
        record.gasCost = gasCostCalculator.calculate(
            distanceKm: record.totalDistanceKm,
            fuelEfficiency: record.fuelEfficiency,
            pricePerLiter: record.gasPricePerLiter
        )

        try? modelContext?.save()

        // 通知送信
        notificationManager.sendDriveCompletionNotification(
            tollCost: record.tollCost,
            gasCost: record.gasCost,
            totalCost: record.totalCost,
            recordId: record.id
        )

        currentRecord = nil
        gpsPoints = []
    }

    // MARK: - Private Methods

    private func setupLocationCallback() {
        locationManager.onLocationUpdate = { [weak self] location in
            Task { @MainActor in
                self?.handleLocationUpdate(location)
            }
        }
    }

    private func handleLocationUpdate(_ location: CLLocation) {
        guard isRecording else { return }

        let point = GPSPoint(location: location)
        gpsPoints.append(point)
        modelContext?.insert(point)

        // 距離計算
        if let lastLoc = lastLocation {
            let distance = location.distance(from: lastLoc)
            if distance > 5 { // 5m以上の移動があった場合
                currentDistanceMeters += distance
                lastMovementTime = Date()
            }
        }
        lastLocation = location

        // 自動停止判定
        checkAutoStop()
    }

    private func checkAutoStop() {
        guard let lastMovement = lastMovementTime else { return }
        let idleTime = Date().timeIntervalSince(lastMovement)
        if idleTime >= autoStopSeconds {
            stopRecording()
        }
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self, let record = self.currentRecord else { return }
                self.elapsedTime = Date().timeIntervalSince(record.startTime)
                self.checkAutoStop()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
