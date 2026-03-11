import MapKit
import SwiftUI

/// ViewModel for a single location search field (e.g. origin or destination). Used by views that need isolated search state.
@MainActor
final class LocationSearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var selectedWaypoint: Waypoint?

    private let locationService: LocationService

    var completions: [MKLocalSearchCompletion] {
        locationService.completions
    }

    init(locationService: LocationService = LocationService()) {
        self.locationService = locationService
    }

    func startSearch() {
        locationService.startSearch(query: query)
    }

    func cancelSearch() {
        locationService.cancelSearch()
    }

    func select(_ completion: MKLocalSearchCompletion) async {
        if let w = await locationService.waypoint(from: completion) {
            selectedWaypoint = w
            query = w.title
        }
        locationService.cancelSearch()
    }
}
