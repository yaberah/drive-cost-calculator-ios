import Foundation
import CoreLocation

/// 検出された高速道路区間
struct DetectedHighwaySection {
    let entryIC: HighwayIC
    let exitIC: HighwayIC
    let entryTime: Date
    let exitTime: Date
    let distanceKm: Double
    let gpsPoints: [GPSPoint]
}

/// GPSログから高速道路区間を検出するサービス
class HighwayDetector {
    private let icDatabase = HighwayICDatabase.shared

    /// 高速走行と判定する速度閾値（km/h）
    private let highwaySpeedThreshold: Double = 60.0
    /// 高速走行継続の最小時間（秒）
    private let minHighwayDuration: TimeInterval = 120
    /// IC検出の距離閾値（メートル）
    private let icDetectionRadius: CLLocationDistance = 500

    /// GPSログから高速道路区間を検出
    func detectHighwaySections(from gpsPoints: [GPSPoint]) -> [DetectedHighwaySection] {
        guard gpsPoints.count >= 2 else { return [] }

        let sortedPoints = gpsPoints.sorted { $0.timestamp < $1.timestamp }

        // ステップ1: 高速走行区間を特定
        let highSpeedSegments = identifyHighSpeedSegments(sortedPoints)

        // ステップ2: 各高速走行区間について入口・出口ICを推定
        var sections: [DetectedHighwaySection] = []

        for segment in highSpeedSegments {
            if let section = matchICsForSegment(segment) {
                sections.append(section)
            }
        }

        return sections
    }

    // MARK: - Private Methods

    /// 高速走行区間（速度閾値以上が一定時間継続）を特定
    private func identifyHighSpeedSegments(_ points: [GPSPoint]) -> [[GPSPoint]] {
        var segments: [[GPSPoint]] = []
        var currentSegment: [GPSPoint] = []
        var isInHighSpeedZone = false

        for point in points {
            let speedKmh = point.speedKmh

            if speedKmh >= highwaySpeedThreshold {
                if !isInHighSpeedZone {
                    isInHighSpeedZone = true
                    currentSegment = []
                }
                currentSegment.append(point)
            } else {
                if isInHighSpeedZone {
                    // 高速区間の終了判定
                    // 一時的な減速（SA/PAなど）を考慮して、低速が30秒以上続いた場合に区間終了
                    if let lastHighSpeed = currentSegment.last,
                       point.timestamp.timeIntervalSince(lastHighSpeed.timestamp) > 30 {
                        if isValidHighwaySegment(currentSegment) {
                            segments.append(currentSegment)
                        }
                        isInHighSpeedZone = false
                        currentSegment = []
                    } else {
                        // まだ一時的な減速の可能性
                        currentSegment.append(point)
                    }
                }
            }
        }

        // 最後の区間を処理
        if isInHighSpeedZone && isValidHighwaySegment(currentSegment) {
            segments.append(currentSegment)
        }

        return segments
    }

    /// 高速走行区間の最小要件をチェック
    private func isValidHighwaySegment(_ points: [GPSPoint]) -> Bool {
        guard let first = points.first, let last = points.last else { return false }
        let duration = last.timestamp.timeIntervalSince(first.timestamp)
        return duration >= minHighwayDuration
    }

    /// 高速走行区間に対して入口・出口ICをマッチング
    private func matchICsForSegment(_ segment: [GPSPoint]) -> DetectedHighwaySection? {
        guard let firstPoint = segment.first, let lastPoint = segment.last else { return nil }

        // 区間の前後でICを検索（少し広い範囲で検索）
        let entrySearchRadius: CLLocationDistance = 1000
        let exitSearchRadius: CLLocationDistance = 1000

        // 入口IC: 高速区間の最初のポイント付近を検索
        var entryIC: HighwayIC?
        var entryTime = firstPoint.timestamp

        // 高速区間開始前の数ポイントも含めて検索
        for point in segment.prefix(10) {
            if let ic = icDatabase.findNearestIC(to: point.coordinate, within: entrySearchRadius) {
                entryIC = ic
                entryTime = point.timestamp
                break
            }
        }

        // 出口IC: 高速区間の最後のポイント付近を検索
        var exitIC: HighwayIC?
        var exitTime = lastPoint.timestamp

        for point in segment.suffix(10).reversed() {
            if let ic = icDatabase.findNearestIC(to: point.coordinate, within: exitSearchRadius) {
                exitIC = ic
                exitTime = point.timestamp
                break
            }
        }

        // 入口・出口ICが見つかった場合のみ区間として返す
        guard let entry = entryIC, let exit = exitIC, entry.id != exit.id else { return nil }

        // 走行距離を計算
        let distanceMeters = calculateSegmentDistance(segment)
        let distanceKm = distanceMeters / 1000.0

        return DetectedHighwaySection(
            entryIC: entry,
            exitIC: exit,
            entryTime: entryTime,
            exitTime: exitTime,
            distanceKm: distanceKm,
            gpsPoints: segment
        )
    }

    /// 区間内のGPSポイント間の合計距離を計算
    private func calculateSegmentDistance(_ points: [GPSPoint]) -> Double {
        var totalDistance: Double = 0
        for i in 1..<points.count {
            let prev = CLLocation(latitude: points[i-1].latitude, longitude: points[i-1].longitude)
            let curr = CLLocation(latitude: points[i].latitude, longitude: points[i].longitude)
            totalDistance += curr.distance(from: prev)
        }
        return totalDistance
    }
}
