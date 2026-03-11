import CoreLocation
import Foundation

/// Dog policy for a place (hotel or restaurant).
struct DogPolicy: Equatable, Sendable {
    var allowed: Bool
    /// Pet fee in dollars; nil if none or unknown.
    var feeDollars: Int?
    /// Weight/size limit in lbs; nil if no limit.
    var sizeLimitLbs: Int?
    /// Free-form notes, e.g. "2 dogs max", "Patio only".
    var notes: String
    /// True if sourced from curated/confirmed data; false if inferred.
    var isConfirmed: Bool

    static let unknown = DogPolicy(allowed: true, feeDollars: nil, sizeLimitLbs: nil, notes: "", isConfirmed: false)
}

enum PlaceCategory: String, CaseIterable, Codable, Sendable {
    case hotel
    case restaurant
    case park
}

/// A point of interest (hotel, restaurant, park) with dog-friendly info.
struct Place: Identifiable, Equatable, Sendable {
    let id: UUID
    var name: String
    var coordinate: CLLocationCoordinate2D
    var category: PlaceCategory
    var rating: Double?
    var priceLevel: Int? // 1–4
    var dogPolicy: DogPolicy
    /// Distance from route in miles (for hotels/restaurants along the way).
    var distanceFromRouteMiles: Double?
    /// For restaurants: distance from the suggested hotel for this leg.
    var distanceFromHotelMiles: Double?
    var address: String?
    var externalBookingURL: URL?
    /// Optional image URL or asset name for thumbnail.
    var imageName: String?

    init(
        id: UUID = UUID(),
        name: String,
        coordinate: CLLocationCoordinate2D,
        category: PlaceCategory,
        rating: Double? = nil,
        priceLevel: Int? = nil,
        dogPolicy: DogPolicy = .unknown,
        distanceFromRouteMiles: Double? = nil,
        distanceFromHotelMiles: Double? = nil,
        address: String? = nil,
        externalBookingURL: URL? = nil,
        imageName: String? = nil
    ) {
        self.id = id
        self.name = name
        self.coordinate = coordinate
        self.category = category
        self.rating = rating
        self.priceLevel = priceLevel
        self.dogPolicy = dogPolicy
        self.distanceFromRouteMiles = distanceFromRouteMiles
        self.distanceFromHotelMiles = distanceFromHotelMiles
        self.address = address
        self.externalBookingURL = externalBookingURL
        self.imageName = imageName
    }
}

extension CLLocationCoordinate2D: @retroactive Equatable {
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}
