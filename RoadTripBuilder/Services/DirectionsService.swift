import CoreLocation
import Foundation
import MapKit

/// Fetches driving route between two points using MapKit and returns step-by-step geometry for leg splitting.
@MainActor
final class DirectionsService {
    private let defaultMilesPerHour: Double = 60

    /// Request a route from origin to destination. Returns the route and polyline, or nil if routing fails.
    func route(from origin: Waypoint, to destination: Waypoint) async -> MKRoute? {
        let request = MKDirections.Request()
        request.source = mkMapItem(for: origin)
        request.destination = mkMapItem(for: destination)
        request.transportType = .automobile
        request.requestsAlternateRoutes = false

        let directions = MKDirections(request: request)
        do {
            let response = try await directions.calculate()
            return response.routes.first
        } catch {
            return nil
        }
    }

    /// Returns cumulative distances (in miles) at each route step, plus the full polyline.
    func routeStepsWithDistances(from origin: Waypoint, to destination: Waypoint) async -> (steps: [(CLLocationCoordinate2D, cumulativeMiles: Double)], polyline: MKPolyline)? {
        guard let route = await route(from: origin, to: destination) else { return nil }
        let polyline = route.polyline
        var steps: [(CLLocationCoordinate2D, Double)] = []
        var cumulativeMiles: Double = 0
        let points = UnsafeMutablePointer<CLLocationCoordinate2D>.allocate(capacity: polyline.pointCount)
        polyline.getCoordinates(points, range: NSRange(location: 0, length: polyline.pointCount))
        for i in 0 ..< polyline.pointCount {
            let coord = points[i]
            if i > 0 {
                let prev = points[i - 1]
                let from = CLLocation(latitude: prev.latitude, longitude: prev.longitude)
                let to = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
                let d = from.distance(from: to)
                cumulativeMiles += d / 1609.34 // meters to miles
            }
            steps.append((coord, cumulativeMiles))
        }
        points.deallocate()
        return (steps, polyline)
    }

    private func mkMapItem(for waypoint: Waypoint) -> MKMapItem {
        if let item = waypoint.mapItem { return item }
        let placemark = MKPlacemark(coordinate: waypoint.coordinate)
        let item = MKMapItem(placemark: placemark)
        item.name = waypoint.title
        return item
    }
}
