import CoreLocation
import Foundation

/// Arrival preference for each day (e.g. "by 6pm" vs flexible).
enum ArrivalPreference: String, CaseIterable, Identifiable, Sendable {
    case flexible = "Whenever"
    case by5pm = "By 5pm"
    case by6pm = "By 6pm"
    case by7pm = "By 7pm"
    var id: String { rawValue }
}

/// Max daily driving distance (in miles); used to split route into legs.
struct DailyDrivingPreference: Equatable, Sendable {
    /// Max miles per day; nil means "flexible" (app will use a default, e.g. ~400).
    var maxMilesPerDay: Int?
    /// Alternative: max driving hours per day (converted to miles using average speed).
    var maxHoursPerDay: Double?

    static let flexible = DailyDrivingPreference(maxMilesPerDay: nil, maxHoursPerDay: nil)
    static func miles(_ m: Int) -> DailyDrivingPreference { DailyDrivingPreference(maxMilesPerDay: m, maxHoursPerDay: nil) }
    static func hours(_ h: Double) -> DailyDrivingPreference { DailyDrivingPreference(maxMilesPerDay: nil, maxHoursPerDay: h) }
}

/// A planned road trip: origin, destination, preferences, and computed legs.
struct Trip: Identifiable, Equatable {
    let id: UUID
    var origin: Waypoint
    var destination: Waypoint
    var startDate: Date?
    var dailyDriving: DailyDrivingPreference
    var arrivalPreference: ArrivalPreference
    var dogProfile: DogProfile
    var legs: [TripLeg]

    init(
        id: UUID = UUID(),
        origin: Waypoint,
        destination: Waypoint,
        startDate: Date? = nil,
        dailyDriving: DailyDrivingPreference = .flexible,
        arrivalPreference: ArrivalPreference = .flexible,
        dogProfile: DogProfile = .default,
        legs: [TripLeg] = []
    ) {
        self.id = id
        self.origin = origin
        self.destination = destination
        self.startDate = startDate
        self.dailyDriving = dailyDriving
        self.arrivalPreference = arrivalPreference
        self.dogProfile = dogProfile
        self.legs = legs
    }

    var totalDistanceMiles: Double {
        legs.reduce(0) { $0 + $1.distanceMiles }
    }

    var totalDriveMinutes: Int {
        legs.reduce(0) { $0 + $1.driveDurationMinutes }
    }

    var numberOfDays: Int { legs.count }
}
