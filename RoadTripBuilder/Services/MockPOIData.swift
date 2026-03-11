import CoreLocation
import Foundation
import MapKit

enum MockPOIData {
    private static func offset(_ base: CLLocationCoordinate2D, milesLat: Double = 0, milesLng: Double = 0) -> CLLocationCoordinate2D {
        // ~69 miles per degree latitude; longitude varies by latitude
        let latDeg = milesLat / 69.0
        let lngDeg = milesLng / (69.0 * max(0.3, cos(base.latitude * .pi / 180)))
        return CLLocationCoordinate2D(latitude: base.latitude + latDeg, longitude: base.longitude + lngDeg)
    }

    static func hotels(near coordinate: CLLocationCoordinate2D, limit: Int) -> [Place] {
        let templates: [(String, Int?, Int?, String, Bool)] = [
            ("Paw-friendly Inn", 25, 50, "Dogs under 50 lbs. $25/night.", true),
            ("Comfort Stay", 0, nil, "No pet fee. All sizes welcome.", true),
            ("Roadside Lodge", 15, nil, "Pet fee $15. Dog beds on request.", true),
            ("Trail's End Motel", 20, 75, "Dogs under 75 lbs. $20/night.", true),
            ("Ruff & Rest Hotel", 30, 40, "Small dogs preferred. $30/night.", true),
        ]
        return templates.prefix(limit).enumerated().map { i, t in
            Place(
                name: t.0,
                coordinate: offset(coordinate, milesLat: Double(i) * 0.08, milesLng: Double(i % 2) * 0.05),
                category: .hotel,
                rating: Double(36 + (i % 5)) / 10,
                priceLevel: (i % 3) + 1,
                dogPolicy: DogPolicy(allowed: true, feeDollars: t.1, sizeLimitLbs: t.2, notes: t.3, isConfirmed: t.4),
                distanceFromRouteMiles: Double(i) * 0.3,
                address: "\(123 + i) Main St",
                externalBookingURL: URL(string: "https://example.com/book/\(t.0.replacingOccurrences(of: " ", with: "-"))"),
                imageName: nil
            )
        }
    }

    static func restaurants(near coordinate: CLLocationCoordinate2D, limit: Int) -> [Place] {
        let templates: [(String, String)] = [
            ("Patio Grill", "Dog-friendly patio. Water bowls provided."),
            ("The Bark & Bite", "Dogs welcome on terrace. Treats available."),
            ("Roadhouse Diner", "Outdoor seating. Pet-friendly."),
        ]
        return templates.prefix(limit).enumerated().map { i, t in
            Place(
                name: t.0,
                coordinate: offset(coordinate, milesLat: Double(i) * 0.06, milesLng: -0.02),
                category: .restaurant,
                rating: Double(38 + i) / 10,
                priceLevel: (i % 2) + 1,
                dogPolicy: DogPolicy(allowed: true, feeDollars: nil, sizeLimitLbs: nil, notes: t.1, isConfirmed: true),
                distanceFromRouteMiles: Double(i) * 0.2,
                distanceFromHotelMiles: Double(i + 1) * 0.15,
                address: "\(456 + i) Oak Ave",
                externalBookingURL: nil,
                imageName: nil
            )
        }
    }

    static func stretchStops(along leg: TripLeg, limit: Int) -> [Place] {
        guard let poly = leg.polyline, poly.pointCount >= 2 else { return [] }
        let pts = UnsafeMutablePointer<CLLocationCoordinate2D>.allocate(capacity: poly.pointCount)
        poly.getCoordinates(pts, range: NSRange(location: 0, length: poly.pointCount))
        let mid = poly.pointCount / 2
        let coord = pts[mid]
        pts.deallocate()
        return (0 ..< min(limit, 2)).map { i in
            Place(
                name: i == 0 ? "Rest Area – Pet Relief" : "Riverside Park",
                coordinate: offset(coord, milesLat: Double(i) * 0.05),
                category: .park,
                rating: nil,
                priceLevel: nil,
                dogPolicy: DogPolicy(allowed: true, feeDollars: nil, sizeLimitLbs: nil, notes: "Off-leash area", isConfirmed: true),
                distanceFromRouteMiles: 0.1,
                imageName: nil
            )
        }
    }
}
