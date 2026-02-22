import Foundation
import SwiftData

@Model
final class DriveRecord {
    var id: UUID
    var startTime: Date
    var endTime: Date?
    var totalDistanceMeters: Double
    var tollCost: Double
    var gasCost: Double
    var isHighwayUsed: Bool
    var vehicleClassRaw: String
    var fuelEfficiency: Double
    var gasPricePerLiter: Double
    var hasETC: Bool

    @Relationship(deleteRule: .cascade)
    var gpsPoints: [GPSPoint]

    @Relationship(deleteRule: .cascade)
    var tollSections: [TollSection]

    var totalCost: Double {
        tollCost + gasCost
    }

    var totalDistanceKm: Double {
        totalDistanceMeters / 1000.0
    }

    var duration: TimeInterval? {
        guard let end = endTime else { return nil }
        return end.timeIntervalSince(startTime)
    }

    var durationText: String {
        guard let duration = duration else { return "--" }
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        if hours > 0 {
            return "\(hours)時間\(minutes)分"
        }
        return "\(minutes)分"
    }

    var vehicleClass: VehicleClass {
        VehicleClass(rawValue: vehicleClassRaw) ?? .standard
    }

    init(
        startTime: Date = Date(),
        vehicleClass: VehicleClass = .standard,
        fuelEfficiency: Double = 15.0,
        gasPricePerLiter: Double = 170.0,
        hasETC: Bool = true
    ) {
        self.id = UUID()
        self.startTime = startTime
        self.endTime = nil
        self.totalDistanceMeters = 0
        self.tollCost = 0
        self.gasCost = 0
        self.isHighwayUsed = false
        self.vehicleClassRaw = vehicleClass.rawValue
        self.fuelEfficiency = fuelEfficiency
        self.gasPricePerLiter = gasPricePerLiter
        self.hasETC = hasETC
        self.gpsPoints = []
        self.tollSections = []
    }
}
