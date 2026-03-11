import CoreLocation
import Foundation
import MapKit

/// Represents a geocoded start or end point (origin/destination).
struct Waypoint: Identifiable, Equatable {
    let id: UUID
    var title: String
    var subtitle: String?
    var coordinate: CLLocationCoordinate2D
    var mapItem: MKMapItem?

    init(id: UUID = UUID(), title: String, subtitle: String? = nil, coordinate: CLLocationCoordinate2D, mapItem: MKMapItem? = nil) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.coordinate = coordinate
        self.mapItem = mapItem
    }
}
