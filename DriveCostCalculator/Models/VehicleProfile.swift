import Foundation
import SwiftData

enum VehicleClass: String, Codable, CaseIterable {
    case kei = "軽自動車"
    case standard = "普通車"
    case medium = "中型車"
    case large = "大型車"
    case extraLarge = "特大車"

    var tollMultiplier: Double {
        switch self {
        case .kei: return 0.8
        case .standard: return 1.0
        case .medium: return 1.2
        case .large: return 1.65
        case .extraLarge: return 2.75
        }
    }
}

enum FuelType: String, Codable, CaseIterable {
    case regular = "レギュラー"
    case premium = "ハイオク"
    case diesel = "軽油"
    case electric = "電気"
}

@Model
final class VehicleProfile {
    var id: UUID
    var name: String
    var vehicleClassRaw: String
    var fuelEfficiency: Double // km/L
    var fuelTypeRaw: String
    var gasPricePerLiter: Double // yen
    var hasETC: Bool
    var isDefault: Bool
    var createdAt: Date

    var vehicleClass: VehicleClass {
        get { VehicleClass(rawValue: vehicleClassRaw) ?? .standard }
        set { vehicleClassRaw = newValue.rawValue }
    }

    var fuelType: FuelType {
        get { FuelType(rawValue: fuelTypeRaw) ?? .regular }
        set { fuelTypeRaw = newValue.rawValue }
    }

    init(
        name: String = "マイカー",
        vehicleClass: VehicleClass = .standard,
        fuelEfficiency: Double = 15.0,
        fuelType: FuelType = .regular,
        gasPricePerLiter: Double = 170.0,
        hasETC: Bool = true,
        isDefault: Bool = true
    ) {
        self.id = UUID()
        self.name = name
        self.vehicleClassRaw = vehicleClass.rawValue
        self.fuelEfficiency = fuelEfficiency
        self.fuelTypeRaw = fuelType.rawValue
        self.gasPricePerLiter = gasPricePerLiter
        self.hasETC = hasETC
        self.isDefault = isDefault
        self.createdAt = Date()
    }
}
