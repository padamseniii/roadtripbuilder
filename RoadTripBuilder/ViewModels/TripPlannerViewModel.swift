import CoreLocation
import Foundation
import MapKit
import SwiftUI

@MainActor
final class TripPlannerViewModel: ObservableObject {
    enum DrivingStyle: String, CaseIterable, Identifiable {
        case flexible = "I'm flexible"
        case shortDays = "Short days (about 3–4 hours)"
        case medium = "Medium (about 5–6 hours)"
        case longDays = "Long days (about 7+ hours)"
        var id: String { rawValue }
        var maxMilesPerDay: Int? {
            switch self {
            case .flexible: return nil
            case .shortDays: return 240
            case .medium: return 360
            case .longDays: return 480
            }
        }
        var displayTitle: String {
            switch self {
            case .flexible: return "I'm flexible"
            case .shortDays: return "Short days (about 3–4 hours, ~240 miles)"
            case .medium: return "Medium (about 5–6 hours, ~360 miles)"
            case .longDays: return "Long days (about 7+ hours, ~480 miles)"
            }
        }
        static func from(stored: String?) -> DrivingStyle {
            switch stored {
            case "shortDays": return .shortDays
            case "longDays": return .longDays
            default: return .medium
            }
        }
    }

    @Published var originQuery = ""
    @Published var destinationQuery = ""
    @Published var origin: Waypoint?
    @Published var destination: Waypoint?
    @Published var startDate: Date = Date()
    @Published var useStartDate = false
    @Published var drivingStyle: DrivingStyle = .medium
    @Published var arrivalPreference: ArrivalPreference = .flexible
    @Published var dogProfile = DogProfile.default
    @Published var routeInterest: TripInterests = .fastest
    @Published var isBuilding = false
    @Published var buildError: String?

    private let locationService: LocationService
    private let directionsService = DirectionsService()
    private let legCalculator = TripLegCalculator()
    private let poiService = POISearchService()

    var locationCompletions: [MKLocalSearchCompletion] { locationService.completions }

    init(locationService: LocationService = LocationService()) {
        self.locationService = locationService
        self.drivingStyle = Self.DrivingStyle.from(stored: UserDefaults.standard.string(forKey: "defaultDrivingStyle"))
    }

    func startOriginSearch() {
        locationService.startSearch(query: originQuery)
    }

    func startDestinationSearch() {
        locationService.startSearch(query: destinationQuery)
    }

    func cancelSearch() {
        locationService.cancelSearch()
    }

    func selectOrigin(_ completion: MKLocalSearchCompletion) async {
        if let w = await locationService.waypoint(from: completion) {
            origin = w
            originQuery = w.title
        }
        locationService.cancelSearch()
    }

    func selectDestination(_ completion: MKLocalSearchCompletion) async {
        if let w = await locationService.waypoint(from: completion) {
            destination = w
            destinationQuery = w.title
        }
        locationService.cancelSearch()
    }

    func buildTrip() async -> Trip? {
        guard let o = origin, let d = destination else {
            buildError = "Pick where you're leaving from and where you're going so we can plan your route."
            return nil
        }
        buildError = nil
        isBuilding = true
        defer { isBuilding = false }

        let maxMiles = drivingStyle.maxMilesPerDay
        let dailyDriving: DailyDrivingPreference = drivingStyle == .flexible ? .flexible : .miles(drivingStyle.maxMilesPerDay ?? 360)

        guard let (steps, fullPolyline) = await directionsService.routeStepsWithDistances(from: o, to: d) else {
            buildError = "We couldn't find a driving route between these two places. Try different cities or addresses."
            return nil
        }

        let legs = legCalculator.splitIntoLegs(
            steps: steps,
            fullPolyline: fullPolyline,
            origin: o,
            destination: d,
            maxMilesPerDay: maxMiles
        )

        var trip = Trip(
            origin: o,
            destination: d,
            startDate: useStartDate ? startDate : nil,
            dailyDriving: dailyDriving,
            arrivalPreference: arrivalPreference,
            dogProfile: dogProfile,
            legs: legs
        )

        // Attach mock hotels and dinners to each leg
        for i in trip.legs.indices {
            let endCoord = trip.legs[i].endPlace.coordinate
            let hotels = await poiService.fetchHotels(near: endCoord, limit: 3)
            let restaurants = await poiService.fetchRestaurants(near: endCoord, limit: 2)
            trip.legs[i].suggestedHotel = hotels.first
            trip.legs[i].suggestedDinner = restaurants.first
        }

        return trip
    }
}
