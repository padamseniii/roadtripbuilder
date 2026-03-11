import MapKit
import SwiftUI

struct RouteMapView: View {
    var legs: [TripLeg]
    var selectedLegIndex: Int?

    var body: some View {
        MapViewRepresentable(legs: legs, selectedLegIndex: selectedLegIndex)
    }
}

private struct MapViewRepresentable: UIViewRepresentable {
    var legs: [TripLeg]
    var selectedLegIndex: Int?

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.showsUserLocation = false
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        map.removeOverlays(map.overlays)
        map.removeAnnotations(map.annotations)
        for (index, leg) in legs.enumerated() {
            if let poly = leg.polyline {
                map.addOverlay(poly, level: .aboveRoads)
            }
            if index == 0 {
                let start = MKPointAnnotation()
                start.coordinate = leg.startPlace.coordinate
                start.title = leg.startPlace.title
                map.addAnnotation(start)
            }
            let end = MKPointAnnotation()
            end.coordinate = leg.endPlace.coordinate
            end.title = leg.endPlace.title
            map.addAnnotation(end)
        }
        fitMapToLegs(map)
    }

    private func fitMapToLegs(_ map: MKMapView) {
        guard !legs.isEmpty else { return }
        var minLat = 90.0, maxLat = -90.0, minLon = 180.0, maxLon = -180.0
        for leg in legs {
            minLat = min(minLat, leg.startPlace.coordinate.latitude, leg.endPlace.coordinate.latitude)
            maxLat = max(maxLat, leg.startPlace.coordinate.latitude, leg.endPlace.coordinate.latitude)
            minLon = min(minLon, leg.startPlace.coordinate.longitude, leg.endPlace.coordinate.longitude)
            maxLon = max(maxLon, leg.startPlace.coordinate.longitude, leg.endPlace.coordinate.longitude)
        }
        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )
        let span = MKCoordinateSpan(
            latitudeDelta: max((maxLat - minLat) * 1.4, 0.5),
            longitudeDelta: max((maxLon - minLon) * 1.4, 0.5)
        )
        map.setRegion(MKCoordinateRegion(center: center, span: span), animated: true)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let poly = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: poly)
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 4
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}
