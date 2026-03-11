import CoreLocation
import Foundation
@preconcurrency import MapKit

/// Provides location search (autocomplete) and geocoding using MapKit.
@MainActor
final class LocationService: NSObject, ObservableObject {
    private let searchCompleter = MKLocalSearchCompleter()
    private var currentQuery: String = ""

    @Published private(set) var completions: [MKLocalSearchCompletion] = []

    override init() {
        super.init()
        searchCompleter.delegate = self
    }

    func startSearch(query: String) {
        guard query != currentQuery else { return }
        currentQuery = query
        searchCompleter.queryFragment = query
    }

    func cancelSearch() {
        searchCompleter.cancel()
        currentQuery = ""
    }

    /// Convert a completion into a Waypoint by performing a full search.
    func waypoint(from completion: MKLocalSearchCompletion) async -> Waypoint? {
        let request = MKLocalSearch.Request(completion: completion)
        let search = MKLocalSearch(request: request)
        do {
            let response = try await search.start()
            guard let item = response.mapItems.first else { return nil }
            let coord = item.placemark.coordinate
            return Waypoint(
                title: item.name ?? completion.title,
                subtitle: item.placemark.title,
                coordinate: coord,
                mapItem: item
            )
        } catch {
            return nil
        }
    }
}

extension LocationService: MKLocalSearchCompleterDelegate {
    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        let results = completer.results
        Task { @MainActor in
            self.completions = results
        }
    }

    nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        Task { @MainActor in
            self.completions = []
        }
    }
}
