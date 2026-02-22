import Foundation

/// 料金計算結果
struct TollCalculationResult {
    let baseToll: Double
    let discountAmount: Double
    let discountType: ETCDiscountType
    let finalToll: Double
}

/// 高速道路料金を計算するサービス
class TollCalculator {

    /// 検出された高速道路区間の料金を計算
    func calculateToll(
        for section: DetectedHighwaySection,
        vehicleClass: VehicleClass,
        hasETC: Bool
    ) -> TollCalculationResult {
        // 基本料金を検索
        let baseToll = TollRateData.lookupToll(
            entryICId: section.entryIC.id,
            exitICId: section.exitIC.id,
            distanceKm: section.distanceKm,
            vehicleClass: vehicleClass,
            isUrbanEntry: section.entryIC.isUrban,
            isUrbanExit: section.exitIC.isUrban
        )

        // ETC割引判定
        let discountType = ETCDiscountRules.determineDiscount(
            entryTime: section.entryTime,
            exitTime: section.exitTime,
            vehicleClass: vehicleClass,
            isUrbanEntry: section.entryIC.isUrban,
            isUrbanExit: section.exitIC.isUrban,
            hasETC: hasETC
        )

        // 割引額計算
        let discountAmount = ETCDiscountRules.calculateDiscount(
            baseToll: baseToll,
            discountType: discountType
        )

        let finalToll = max(baseToll - discountAmount, 0)
        // 10円単位に丸め
        let roundedFinalToll = ceil(finalToll / 10.0) * 10.0

        return TollCalculationResult(
            baseToll: baseToll,
            discountAmount: discountAmount,
            discountType: discountType,
            finalToll: roundedFinalToll
        )
    }
}
