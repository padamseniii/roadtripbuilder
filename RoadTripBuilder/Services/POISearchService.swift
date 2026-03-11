import CoreLocation
import Foundation
import MapKit

/// Provides dog-friendly hotels and restaurants. MVP uses mock data near a given coordinate.
@MainActor
final class POISearchService {
    /// Fetch dog-friendly hotels near the given coordinate (e.g. end of a leg).
    func fetchHotels(near coordinate: CLLocationCoordinate2D, limit: Int = 5) async -> [Place] {
        MockPOIData.hotels(near: coordinate, limit: limit)
    }

    /// Fetch dog-friendly restaurants near the given coordinate (e.g. near the suggested hotel).
    func fetchRestaurants(near coordinate: CLLocationCoordinate2D, limit: Int = 3) async -> [Place] {
        MockPOIData.restaurants(near: coordinate, limit: limit)
    }

    /// Fetch stretch/rest stops (parks, rest areas) along a leg. Optional for MVP.
    func fetchStretchStops(along leg: TripLeg, limit: Int = 2) async -> [Place] {
        MockPOIData.stretchStops(along: leg, limit: limit)
    }
}
