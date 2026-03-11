import Foundation

/// Represents points of interest / route style (e.g. scenic, fastest). Used when choosing a route based on major POIs.
enum TripInterests: String, CaseIterable, Identifiable, Sendable {
    case fastest = "Fastest route"
    case scenic = "Scenic"
    case avoidHighways = "Avoid highways"
    var id: String { rawValue }
}
