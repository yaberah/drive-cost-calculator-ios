import Foundation

/// 高速道路料金テーブル
/// 実運用ではNEXCOの料金データを定期更新するが、MVPではIC間の距離ベース料金計算を使用
struct TollRateData {
    // NEXCO高速道路の距離別料金単価（普通車基準、1kmあたりの料金）
    // 参考: https://www.driveplaza.com/
    struct RatePerKm {
        /// 大都市近郊区間の料金単価（円/km）
        static let urbanArea: Double = 29.52
        /// 地方部区間の料金単価（円/km）
        static let ruralArea: Double = 24.6
        /// ターミナルチャージ（利用1回あたりの固定料金）
        static let terminalCharge: Double = 150
    }

    /// IC間の料金を計算する（距離ベース）
    /// - Parameters:
    ///   - distanceKm: IC間の走行距離（km）
    ///   - vehicleClass: 車種区分
    ///   - isUrban: 大都市近郊区間かどうか
    /// - Returns: 通常料金（円、10円単位に丸め）
    static func calculateBaseToll(
        distanceKm: Double,
        vehicleClass: VehicleClass,
        isUrban: Bool
    ) -> Double {
        let ratePerKm = isUrban ? RatePerKm.urbanArea : RatePerKm.ruralArea
        let baseToll = RatePerKm.terminalCharge + (distanceKm * ratePerKm)
        let adjustedToll = baseToll * vehicleClass.tollMultiplier
        // 10円単位に切り上げ
        return ceil(adjustedToll / 10.0) * 10.0
    }

    /// IC間の個別料金テーブル（主要区間）
    /// キー: "entryICId_exitICId"、値: 普通車通常料金（円）
    /// 双方向対応（逆方向でも同額）
    static let specificTolls: [String: Double] = [
        // 東名高速道路
        "tomei_tokyo_tomei_yoga": 310,
        "tomei_tokyo_tomei_kawasaki": 520,
        "tomei_tokyo_tomei_yokohama_aoba": 730,
        "tomei_tokyo_tomei_yokohama_machida": 940,
        "tomei_tokyo_tomei_atsugi": 1320,
        "tomei_tokyo_tomei_hadano_nakai": 1820,
        "tomei_tokyo_tomei_ooi_matsuda": 2060,
        "tomei_tokyo_tomei_gotemba": 2570,
        "tomei_tokyo_tomei_numazu": 3070,
        "tomei_tokyo_tomei_fuji": 3500,
        "tomei_tokyo_tomei_shimizu": 4040,
        "tomei_tokyo_tomei_shizuoka": 4380,
        "tomei_tokyo_tomei_yaizu": 4780,
        "tomei_tokyo_tomei_kakegawa": 5500,
        "tomei_tokyo_tomei_hamamatsu": 6220,
        "tomei_tokyo_tomei_hamamatsu_nishi": 6520,
        "tomei_tokyo_tomei_toyokawa": 7100,
        "tomei_tokyo_tomei_okazaki": 7730,
        "tomei_tokyo_tomei_toyota": 8070,
        "tomei_tokyo_tomei_nagoya": 8400,
        "tomei_yoga_tomei_kawasaki": 310,
        "tomei_yoga_tomei_yokohama_aoba": 520,
        "tomei_yokohama_aoba_tomei_yokohama_machida": 310,
        "tomei_yokohama_machida_tomei_atsugi": 520,
        "tomei_atsugi_tomei_hadano_nakai": 730,
        "tomei_atsugi_tomei_gotemba": 1570,
        "tomei_gotemba_tomei_numazu": 620,
        "tomei_gotemba_tomei_fuji": 1150,
        "tomei_shizuoka_tomei_hamamatsu": 2260,
        "tomei_hamamatsu_tomei_nagoya": 2800,
        "tomei_nagoya_tomei_komaki": 730,

        // 中央自動車道
        "chuo_taka井戸_chuo_chofu": 420,
        "chuo_taka井戸_chuo_fuchu": 520,
        "chuo_taka井戸_chuo_hachioji": 730,
        "chuo_taka井戸_chuo_otsuki": 2060,
        "chuo_hachioji_chuo_otsuki": 1420,
        "chuo_hachioji_chuo_kawaguchiko": 1940,
        "chuo_hachioji_chuo_kofu_minami": 2480,

        // 関越自動車道
        "kanetsu_nerima_kanetsu_tokorozawa": 620,
        "kanetsu_nerima_kanetsu_kawagoe": 940,
        "kanetsu_nerima_kanetsu_tsurugashima": 1100,
        "kanetsu_nerima_kanetsu_takasaki": 3250,
        "kanetsu_tokorozawa_kanetsu_kawagoe": 420,

        // 東北自動車道
        "tohoku_kawaguchi_tohoku_iwatsuki": 620,
        "tohoku_kawaguchi_tohoku_kuki": 1050,
        "tohoku_kawaguchi_tohoku_sano": 2160,
        "tohoku_kawaguchi_tohoku_utsunomiya": 3050,
    ]

    /// 料金を検索する
    /// 個別料金テーブルにある場合はそれを使用し、なければ距離ベースで計算
    static func lookupToll(
        entryICId: String,
        exitICId: String,
        distanceKm: Double,
        vehicleClass: VehicleClass,
        isUrbanEntry: Bool,
        isUrbanExit: Bool
    ) -> Double {
        // 個別料金テーブルを検索（双方向）
        let key1 = "\(entryICId)_\(exitICId)"
        let key2 = "\(exitICId)_\(entryICId)"

        if let specificToll = specificTolls[key1] ?? specificTolls[key2] {
            // 普通車基準の料金を車種で調整
            let adjusted = specificToll * vehicleClass.tollMultiplier
            return ceil(adjusted / 10.0) * 10.0
        }

        // 距離ベースで計算（入口・出口のどちらかが都市部なら都市部料金を適用）
        let isUrban = isUrbanEntry || isUrbanExit
        return calculateBaseToll(distanceKm: distanceKm, vehicleClass: vehicleClass, isUrban: isUrban)
    }
}
