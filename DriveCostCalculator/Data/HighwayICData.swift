import Foundation
import CoreLocation

/// 高速道路のIC（インターチェンジ）データ
struct HighwayIC: Identifiable, Codable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
    let highwayName: String
    let region: HighwayRegion
    let isUrban: Bool // 都市部かどうか（休日割引の適用判定に使用）

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}

enum HighwayRegion: String, Codable {
    case east = "NEXCO東日本"
    case central = "NEXCO中日本"
    case west = "NEXCO西日本"
}

/// ICジオフェンスの半径（メートル）
let icGeofenceRadius: CLLocationDistance = 400

/// 高速道路IC一覧（主要なICのサンプルデータ）
/// 実運用ではNEXCO公開データから完全なリストをインポート
struct HighwayICDatabase {
    static let shared = HighwayICDatabase()

    let interchanges: [HighwayIC]

    private init() {
        interchanges = Self.loadICData()
    }

    func findNearestIC(to coordinate: CLLocationCoordinate2D, within radius: CLLocationDistance = icGeofenceRadius) -> HighwayIC? {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        var nearest: HighwayIC?
        var minDistance: CLLocationDistance = radius

        for ic in interchanges {
            let distance = location.distance(from: ic.location)
            if distance < minDistance {
                minDistance = distance
                nearest = ic
            }
        }
        return nearest
    }

    func findIC(byId id: String) -> HighwayIC? {
        interchanges.first { $0.id == id }
    }

    // MARK: - IC Data

    private static func loadICData() -> [HighwayIC] {
        // 主要高速道路のICデータ（サンプル）
        // 実運用ではJSONファイルやバンドルリソースから読み込む
        return [
            // === 東名高速道路 ===
            HighwayIC(id: "tomei_tokyo", name: "東京IC", latitude: 35.6105, longitude: 139.6378, highwayName: "東名高速道路", region: .central, isUrban: true),
            HighwayIC(id: "tomei_yoga", name: "用賀IC", latitude: 35.6263, longitude: 139.6342, highwayName: "東名高速道路", region: .central, isUrban: true),
            HighwayIC(id: "tomei_kawasaki", name: "川崎IC", latitude: 35.5757, longitude: 139.5975, highwayName: "東名高速道路", region: .central, isUrban: true),
            HighwayIC(id: "tomei_yokohama_aoba", name: "横浜青葉IC", latitude: 35.5504, longitude: 139.5211, highwayName: "東名高速道路", region: .central, isUrban: true),
            HighwayIC(id: "tomei_yokohama_machida", name: "横浜町田IC", latitude: 35.5210, longitude: 139.4658, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_atsugi", name: "厚木IC", latitude: 35.4458, longitude: 139.3608, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_hadano_nakai", name: "秦野中井IC", latitude: 35.3656, longitude: 139.2261, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_ooi_matsuda", name: "大井松田IC", latitude: 35.3347, longitude: 139.1575, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_gotemba", name: "御殿場IC", latitude: 35.2889, longitude: 138.9422, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_susono", name: "裾野IC", latitude: 35.1856, longitude: 138.9217, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_numazu", name: "沼津IC", latitude: 35.1192, longitude: 138.8647, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_fuji", name: "富士IC", latitude: 35.1453, longitude: 138.6719, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_shimizu", name: "清水IC", latitude: 35.0578, longitude: 138.4786, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_shizuoka", name: "静岡IC", latitude: 34.9861, longitude: 138.3783, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_yaizu", name: "焼津IC", latitude: 34.8778, longitude: 138.2969, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_yoshida", name: "吉田IC", latitude: 34.8044, longitude: 138.2478, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_kakegawa", name: "掛川IC", latitude: 34.7608, longitude: 138.0194, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_fukuroi", name: "袋井IC", latitude: 34.7517, longitude: 137.9261, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_hamamatsu", name: "浜松IC", latitude: 34.7478, longitude: 137.7603, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_hamamatsu_nishi", name: "浜松西IC", latitude: 34.7558, longitude: 137.6703, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_mikkabi", name: "三ヶ日IC", latitude: 34.7878, longitude: 137.5253, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_toyokawa", name: "豊川IC", latitude: 34.8258, longitude: 137.3925, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_okazaki", name: "岡崎IC", latitude: 34.9242, longitude: 137.1603, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_toyota", name: "豊田IC", latitude: 35.0453, longitude: 137.0728, highwayName: "東名高速道路", region: .central, isUrban: false),
            HighwayIC(id: "tomei_nagoya", name: "名古屋IC", latitude: 35.1547, longitude: 136.9933, highwayName: "東名高速道路", region: .central, isUrban: true),
            HighwayIC(id: "tomei_komaki", name: "小牧IC", latitude: 35.2833, longitude: 136.9314, highwayName: "東名高速道路", region: .central, isUrban: false),

            // === 中央自動車道 ===
            HighwayIC(id: "chuo_taka井戸", name: "高井戸IC", latitude: 35.6839, longitude: 139.6028, highwayName: "中央自動車道", region: .central, isUrban: true),
            HighwayIC(id: "chuo_chofu", name: "調布IC", latitude: 35.6614, longitude: 139.5536, highwayName: "中央自動車道", region: .central, isUrban: true),
            HighwayIC(id: "chuo_fuchu", name: "府中IC", latitude: 35.6689, longitude: 139.4656, highwayName: "中央自動車道", region: .central, isUrban: true),
            HighwayIC(id: "chuo_hachioji", name: "八王子IC", latitude: 35.6489, longitude: 139.3325, highwayName: "中央自動車道", region: .central, isUrban: false),
            HighwayIC(id: "chuo_otsuki", name: "大月IC", latitude: 35.6117, longitude: 138.9425, highwayName: "中央自動車道", region: .central, isUrban: false),
            HighwayIC(id: "chuo_kawaguchiko", name: "河口湖IC", latitude: 35.5011, longitude: 138.7578, highwayName: "中央自動車道", region: .central, isUrban: false),
            HighwayIC(id: "chuo_kofu_minami", name: "甲府南IC", latitude: 35.6147, longitude: 138.5717, highwayName: "中央自動車道", region: .central, isUrban: false),
            HighwayIC(id: "chuo_suwa", name: "諏訪IC", latitude: 36.0306, longitude: 138.1142, highwayName: "中央自動車道", region: .central, isUrban: false),

            // === 関越自動車道 ===
            HighwayIC(id: "kanetsu_nerima", name: "練馬IC", latitude: 35.7533, longitude: 139.6267, highwayName: "関越自動車道", region: .east, isUrban: true),
            HighwayIC(id: "kanetsu_tokorozawa", name: "所沢IC", latitude: 35.7917, longitude: 139.4853, highwayName: "関越自動車道", region: .east, isUrban: true),
            HighwayIC(id: "kanetsu_kawagoe", name: "川越IC", latitude: 35.8606, longitude: 139.4389, highwayName: "関越自動車道", region: .east, isUrban: false),
            HighwayIC(id: "kanetsu_tsurugashima", name: "鶴ヶ島IC", latitude: 35.9239, longitude: 139.3922, highwayName: "関越自動車道", region: .east, isUrban: false),
            HighwayIC(id: "kanetsu_takasaki", name: "高崎IC", latitude: 36.3150, longitude: 139.0358, highwayName: "関越自動車道", region: .east, isUrban: false),

            // === 東北自動車道 ===
            HighwayIC(id: "tohoku_kawaguchi", name: "川口IC", latitude: 35.8317, longitude: 139.7228, highwayName: "東北自動車道", region: .east, isUrban: true),
            HighwayIC(id: "tohoku_iwatsuki", name: "岩槻IC", latitude: 35.9342, longitude: 139.7019, highwayName: "東北自動車道", region: .east, isUrban: false),
            HighwayIC(id: "tohoku_kuki", name: "久喜IC", latitude: 36.0689, longitude: 139.6653, highwayName: "東北自動車道", region: .east, isUrban: false),
            HighwayIC(id: "tohoku_sano", name: "佐野IC", latitude: 36.3164, longitude: 139.5942, highwayName: "東北自動車道", region: .east, isUrban: false),
            HighwayIC(id: "tohoku_utsunomiya", name: "宇都宮IC", latitude: 36.5556, longitude: 139.8872, highwayName: "東北自動車道", region: .east, isUrban: false),

            // === 常磐自動車道 ===
            HighwayIC(id: "joban_misato", name: "三郷IC", latitude: 35.8350, longitude: 139.8683, highwayName: "常磐自動車道", region: .east, isUrban: true),
            HighwayIC(id: "joban_kashiwa", name: "柏IC", latitude: 35.8742, longitude: 139.9508, highwayName: "常磐自動車道", region: .east, isUrban: false),
            HighwayIC(id: "joban_tsukuba", name: "谷田部IC", latitude: 36.0292, longitude: 140.0328, highwayName: "常磐自動車道", region: .east, isUrban: false),

            // === 名神高速道路 ===
            HighwayIC(id: "meishin_komaki", name: "小牧IC(名神)", latitude: 35.2833, longitude: 136.9314, highwayName: "名神高速道路", region: .central, isUrban: false),
            HighwayIC(id: "meishin_ichinomiya", name: "一宮IC", latitude: 35.3028, longitude: 136.8011, highwayName: "名神高速道路", region: .central, isUrban: false),
            HighwayIC(id: "meishin_gifu_hashima", name: "岐阜羽島IC", latitude: 35.3139, longitude: 136.6897, highwayName: "名神高速道路", region: .central, isUrban: false),
            HighwayIC(id: "meishin_ogaki", name: "大垣IC", latitude: 35.3478, longitude: 136.5958, highwayName: "名神高速道路", region: .central, isUrban: false),
            HighwayIC(id: "meishin_sekigahara", name: "関ヶ原IC", latitude: 35.3692, longitude: 136.4628, highwayName: "名神高速道路", region: .central, isUrban: false),
            HighwayIC(id: "meishin_maibara", name: "米原IC", latitude: 35.3289, longitude: 136.3069, highwayName: "名神高速道路", region: .central, isUrban: false),
            HighwayIC(id: "meishin_hikone", name: "彦根IC", latitude: 35.2664, longitude: 136.2447, highwayName: "名神高速道路", region: .central, isUrban: false),
            HighwayIC(id: "meishin_ritto", name: "栗東IC", latitude: 35.0247, longitude: 135.9806, highwayName: "名神高速道路", region: .west, isUrban: false),
            HighwayIC(id: "meishin_kyoto_minami", name: "京都南IC", latitude: 34.9497, longitude: 135.7575, highwayName: "名神高速道路", region: .west, isUrban: true),
            HighwayIC(id: "meishin_ibaraki", name: "茨木IC", latitude: 34.8258, longitude: 135.5567, highwayName: "名神高速道路", region: .west, isUrban: true),
            HighwayIC(id: "meishin_suita", name: "吹田IC", latitude: 34.7739, longitude: 135.5206, highwayName: "名神高速道路", region: .west, isUrban: true),

            // === 東関東自動車道 ===
            HighwayIC(id: "higashikanto_miyano", name: "宮野木JCT", latitude: 35.6511, longitude: 140.0958, highwayName: "東関東自動車道", region: .east, isUrban: true),
            HighwayIC(id: "higashikanto_narita", name: "成田IC", latitude: 35.7831, longitude: 140.3192, highwayName: "東関東自動車道", region: .east, isUrban: false),

            // === 首都高速道路（主要出入口のみ） ===
            HighwayIC(id: "shutoko_kasumigaseki", name: "霞が関IC", latitude: 35.6731, longitude: 139.7497, highwayName: "首都高速道路", region: .east, isUrban: true),
            HighwayIC(id: "shutoko_ginza", name: "銀座IC", latitude: 35.6689, longitude: 139.7639, highwayName: "首都高速道路", region: .east, isUrban: true),
            HighwayIC(id: "shutoko_shibuya", name: "渋谷IC", latitude: 35.6522, longitude: 139.7083, highwayName: "首都高速道路", region: .east, isUrban: true),
            HighwayIC(id: "shutoko_shinjuku", name: "新宿IC", latitude: 35.6917, longitude: 139.6886, highwayName: "首都高速道路", region: .east, isUrban: true),
            HighwayIC(id: "shutoko_ikebukuro", name: "池袋IC", latitude: 35.7319, longitude: 139.7128, highwayName: "首都高速道路", region: .east, isUrban: true),

            // === 阪神高速道路（主要出入口のみ） ===
            HighwayIC(id: "hanshin_umeda", name: "梅田IC", latitude: 34.7025, longitude: 135.4983, highwayName: "阪神高速道路", region: .west, isUrban: true),
            HighwayIC(id: "hanshin_namba", name: "難波IC", latitude: 34.6636, longitude: 135.5025, highwayName: "阪神高速道路", region: .west, isUrban: true),
        ]
    }
}
