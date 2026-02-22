import Foundation
import SwiftData
import CoreLocation

@Model
final class GPSPoint {
    var id: UUID
    var latitude: Double
    var longitude: Double
    var altitude: Double
    var speed: Double // m/s
    var timestamp: Date
    var horizontalAccuracy: Double

    var driveRecord: DriveRecord?

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var speedKmh: Double {
        speed * 3.6
    }

    var location: CLLocation {
        CLLocation(
            coordinate: coordinate,
            altitude: altitude,
            horizontalAccuracy: horizontalAccuracy,
            verticalAccuracy: -1,
            timestamp: timestamp
        )
    }

    init(location: CLLocation) {
        self.id = UUID()
        self.latitude = location.coordinate.latitude
        self.longitude = location.coordinate.longitude
        self.altitude = location.altitude
        self.speed = max(location.speed, 0)
        self.timestamp = location.timestamp
        self.horizontalAccuracy = location.horizontalAccuracy
    }

    init(latitude: Double, longitude: Double, speed: Double = 0, timestamp: Date = Date()) {
        self.id = UUID()
        self.latitude = latitude
        self.longitude = longitude
        self.altitude = 0
        self.speed = speed
        self.timestamp = timestamp
        self.horizontalAccuracy = 10
    }
}
