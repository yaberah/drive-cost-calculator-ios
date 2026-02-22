import Foundation

/// ETC割引の種別
enum ETCDiscountType: String, Codable {
    case none = "割引なし"
    case midnight = "深夜割引"
    case holiday = "休日割引"
    case weekdayMorningEvening = "平日朝夕割引"

    var discountRate: Double {
        switch self {
        case .none: return 0.0
        case .midnight: return 0.30
        case .holiday: return 0.30
        case .weekdayMorningEvening: return 0.30 // 最大30%
        }
    }
}

/// ETC割引判定ルール
/// データ駆動で管理し、コード変更なしに更新可能な設計
struct ETCDiscountRules {

    /// 適用可能な割引を判定する
    /// - Parameters:
    ///   - entryTime: IC入口通過時刻
    ///   - exitTime: IC出口通過時刻
    ///   - vehicleClass: 車種区分
    ///   - isUrbanEntry: 入口ICが都市部か
    ///   - isUrbanExit: 出口ICが都市部か
    ///   - hasETC: ETC搭載車か
    /// - Returns: 適用される割引種別
    static func determineDiscount(
        entryTime: Date,
        exitTime: Date,
        vehicleClass: VehicleClass,
        isUrbanEntry: Bool,
        isUrbanExit: Bool,
        hasETC: Bool
    ) -> ETCDiscountType {
        guard hasETC else { return .none }

        // 都市部判定（休日割引・平日朝夕割引は地方部のみ対象）
        let isRuralSection = !isUrbanEntry && !isUrbanExit

        // 深夜割引チェック（0:00〜4:00）- 全区間対象
        if isMidnightHours(entryTime: entryTime, exitTime: exitTime) {
            return .midnight
        }

        // 休日割引チェック（土日祝日、地方部のみ、普通車・軽自動車のみ）
        if isRuralSection && isHolidayDiscount(date: entryTime, vehicleClass: vehicleClass) {
            return .holiday
        }

        // 平日朝夕割引チェック（平日6-9時/17-20時、地方部のみ）
        if isRuralSection && isWeekdayMorningEveningDiscount(entryTime: entryTime, exitTime: exitTime) {
            return .weekdayMorningEvening
        }

        return .none
    }

    /// 割引額を計算する
    static func calculateDiscount(baseToll: Double, discountType: ETCDiscountType) -> Double {
        return baseToll * discountType.discountRate
    }

    // MARK: - Private Methods

    /// 深夜時間帯判定（0:00〜4:00にかかっているか）
    private static func isMidnightHours(entryTime: Date, exitTime: Date) -> Bool {
        let calendar = Calendar(identifier: .gregorian)

        // 走行時間が0:00〜4:00の時間帯にかかっているかチェック
        func isInMidnightRange(_ date: Date) -> Bool {
            let hour = calendar.component(.hour, from: date)
            return hour >= 0 && hour < 4
        }

        // 入口または出口が深夜帯であれば適用
        return isInMidnightRange(entryTime) || isInMidnightRange(exitTime)
    }

    /// 休日割引判定
    private static func isHolidayDiscount(date: Date, vehicleClass: VehicleClass) -> Bool {
        // 対象車種: 軽自動車、普通車
        guard vehicleClass == .kei || vehicleClass == .standard else { return false }

        let calendar = Calendar(identifier: .gregorian)
        let weekday = calendar.component(.weekday, from: date)

        // 土(7)・日(1)
        if weekday == 1 || weekday == 7 {
            return true
        }

        // 祝日チェック
        return isJapaneseHoliday(date)
    }

    /// 平日朝夕割引判定（平日6-9時/17-20時）
    private static func isWeekdayMorningEveningDiscount(entryTime: Date, exitTime: Date) -> Bool {
        let calendar = Calendar(identifier: .gregorian)
        let weekday = calendar.component(.weekday, from: entryTime)

        // 平日のみ（月〜金）
        guard weekday >= 2 && weekday <= 6 else { return false }

        // 祝日は除外
        guard !isJapaneseHoliday(entryTime) else { return false }

        func isInMorningEveningRange(_ date: Date) -> Bool {
            let hour = calendar.component(.hour, from: date)
            return (hour >= 6 && hour < 9) || (hour >= 17 && hour < 20)
        }

        return isInMorningEveningRange(entryTime) || isInMorningEveningRange(exitTime)
    }

    /// 日本の祝日判定（簡易版）
    private static func isJapaneseHoliday(_ date: Date) -> Bool {
        let calendar = Calendar(identifier: .gregorian)
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)

        // 固定祝日
        let fixedHolidays: [(Int, Int)] = [
            (1, 1),   // 元日
            (2, 11),  // 建国記念の日
            (2, 23),  // 天皇誕生日
            (4, 29),  // 昭和の日
            (5, 3),   // 憲法記念日
            (5, 4),   // みどりの日
            (5, 5),   // こどもの日
            (8, 11),  // 山の日
            (11, 3),  // 文化の日
            (11, 23), // 勤労感謝の日
        ]

        for (m, d) in fixedHolidays {
            if month == m && day == d {
                return true
            }
        }

        // ハッピーマンデー制度
        let weekday = calendar.component(.weekday, from: date)
        let weekOfMonth = (day - 1) / 7 + 1

        if weekday == 2 { // 月曜日
            if month == 1 && weekOfMonth == 2 { return true } // 成人の日
            if month == 7 && weekOfMonth == 3 { return true } // 海の日
            if month == 9 && weekOfMonth == 3 { return true } // 敬老の日
            if month == 10 && weekOfMonth == 2 { return true } // スポーツの日
        }

        // 春分の日・秋分の日（概算）
        if month == 3 && (day == 20 || day == 21) { return true }
        if month == 9 && (day == 22 || day == 23) { return true }

        return false
    }
}
