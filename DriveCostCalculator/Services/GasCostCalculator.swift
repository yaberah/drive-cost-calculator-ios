import Foundation

/// ガソリン代を計算するサービス
class GasCostCalculator {

    /// ガソリン代を計算
    /// - Parameters:
    ///   - distanceKm: 走行距離（km）
    ///   - fuelEfficiency: 燃費（km/L）
    ///   - pricePerLiter: ガソリン単価（円/L）
    /// - Returns: ガソリン代（円、1円単位に丸め）
    func calculate(distanceKm: Double, fuelEfficiency: Double, pricePerLiter: Double) -> Double {
        guard fuelEfficiency > 0 else { return 0 }
        let litersUsed = distanceKm / fuelEfficiency
        let cost = litersUsed * pricePerLiter
        return round(cost)
    }

    /// 消費燃料量を計算（リットル）
    func fuelConsumption(distanceKm: Double, fuelEfficiency: Double) -> Double {
        guard fuelEfficiency > 0 else { return 0 }
        return distanceKm / fuelEfficiency
    }
}
