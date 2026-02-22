import Foundation
import SwiftData

@Model
final class TollSection {
    var id: UUID
    var entryICId: String
    var entryICName: String
    var exitICId: String
    var exitICName: String
    var entryTime: Date
    var exitTime: Date
    var baseToll: Double
    var discountAmount: Double
    var discountType: String // "none", "midnight", "holiday", "weekdayMorningEvening"
    var finalToll: Double

    var driveRecord: DriveRecord?

    init(
        entryICId: String,
        entryICName: String,
        exitICId: String,
        exitICName: String,
        entryTime: Date,
        exitTime: Date,
        baseToll: Double,
        discountAmount: Double = 0,
        discountType: String = "none",
        finalToll: Double = 0
    ) {
        self.id = UUID()
        self.entryICId = entryICId
        self.entryICName = entryICName
        self.exitICId = exitICId
        self.exitICName = exitICName
        self.entryTime = entryTime
        self.exitTime = exitTime
        self.baseToll = baseToll
        self.discountAmount = discountAmount
        self.discountType = discountType
        self.finalToll = finalToll
    }
}
