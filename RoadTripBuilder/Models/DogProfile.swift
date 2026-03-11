import Foundation

/// User's dog profile for tailoring hotel/restaurant suggestions and comfort.
struct DogProfile: Equatable, Sendable {
    enum SizeCategory: String, CaseIterable, Identifiable {
        case small = "Small (under 25 lbs)"
        case medium = "Medium (25–50 lbs)"
        case large = "Large (50+ lbs)"
        var id: String { rawValue }
    }

    enum EnergyLevel: String, CaseIterable, Identifiable {
        case chill = "Chill"
        case moderate = "Moderate"
        case highEnergy = "High energy"
        var id: String { rawValue }
    }

    var size: SizeCategory
    var energy: EnergyLevel
    /// Optional constraints, e.g. "No stairs", "Needs shade"
    var constraints: String

    static let `default` = DogProfile(
        size: .medium,
        energy: .moderate,
        constraints: ""
    )
}
