import CoreLocation
import Foundation
import MapKit

/// A single day leg of a road trip: start place, end place, drive metrics, and suggested overnight/dinner.
struct TripLeg: Identifiable, Equatable {
    let id: UUID
    var dayIndex: Int
    var startPlace: Waypoint
    var endPlace: Waypoint
    var distanceMiles: Double
    var driveDurationMinutes: Int
    /// Route polyline for this leg only.
    var polyline: MKPolyline?
    /// Suggested dog-friendly hotel for this night (at/near endPlace).
    var suggestedHotel: Place?
    /// User has locked this hotel choice when recalculating legs.
    var isHotelLocked: Bool
    /// Suggested dog-friendly dinner near the hotel.
    var suggestedDinner: Place?
    /// Optional stretch/rest stops along the leg (parks, rest areas).
    var stretchStops: [Place]

    init(
        id: UUID = UUID(),
        dayIndex: Int,
        startPlace: Waypoint,
        endPlace: Waypoint,
        distanceMiles: Double,
        driveDurationMinutes: Int,
        polyline: MKPolyline? = nil,
        suggestedHotel: Place? = nil,
        isHotelLocked: Bool = false,
        suggestedDinner: Place? = nil,
        stretchStops: [Place] = []
    ) {
        self.id = id
        self.dayIndex = dayIndex
        self.startPlace = startPlace
        self.endPlace = endPlace
        self.distanceMiles = distanceMiles
        self.driveDurationMinutes = driveDurationMinutes
        self.polyline = polyline
        self.suggestedHotel = suggestedHotel
        self.isHotelLocked = isHotelLocked
        self.suggestedDinner = suggestedDinner
        self.stretchStops = stretchStops
    }

    var driveDurationFormatted: String {
        let h = driveDurationMinutes / 60
        let m = driveDurationMinutes % 60
        if m == 0 { return "\(h)h" }
        return "\(h)h \(m)m"
    }
}
