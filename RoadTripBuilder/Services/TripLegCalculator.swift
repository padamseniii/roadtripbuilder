import CoreLocation
import Foundation
import MapKit

/// Splits a route into daily legs based on max daily distance (miles) or max hours (converted to miles).
struct TripLegCalculator {
    /// Average speed for hour-to-miles conversion (mph).
    private let averageMilesPerHour: Double = 58

    /// Default max miles per day when user chooses "flexible".
    var defaultMaxMilesPerDay: Int { 400 }

    /// Given full route steps (coordinate + cumulative miles) and full polyline, produce legs that respect maxMilesPerDay.
    /// - Parameters:
    ///   - steps: (coordinate, cumulativeMilesFromStart) for each point along the route
    ///   - fullPolyline: the entire route polyline (we'll create sub-polylines per leg)
    ///   - origin: start waypoint
    ///   - destination: end waypoint
    ///   - maxMilesPerDay: cap per day; uses default if nil
    /// - Returns: Array of TripLeg (day 1, 2, ...) with start/end waypoints and optional polylines
    func splitIntoLegs(
        steps: [(CLLocationCoordinate2D, cumulativeMiles: Double)],
        fullPolyline: MKPolyline,
        origin: Waypoint,
        destination: Waypoint,
        maxMilesPerDay: Int?
    ) -> [TripLeg] {
        let maxMiles = maxMilesPerDay ?? defaultMaxMilesPerDay
        guard !steps.isEmpty else { return [] }

        let totalMiles = steps.last!.cumulativeMiles
        if totalMiles <= 0 {
            let singleLeg = TripLeg(
                dayIndex: 1,
                startPlace: origin,
                endPlace: destination,
                distanceMiles: 0,
                driveDurationMinutes: 0,
                polyline: fullPolyline
            )
            return [singleLeg]
        }

        var legs: [TripLeg] = []
        var currentDayStartIndex = 0
        var currentDayStartMiles: Double = 0
        var dayIndex = 1

        while currentDayStartIndex < steps.count {
            let startCoord = steps[currentDayStartIndex].0
            let startMiles = steps[currentDayStartIndex].cumulativeMiles

            // Find end index for this day: last point where cumulativeMiles - startMiles <= maxMiles
            var endIndex = currentDayStartIndex
            for i in (currentDayStartIndex + 1) ..< steps.count {
                let segmentMiles = steps[i].cumulativeMiles - startMiles
                if segmentMiles <= Double(maxMiles) {
                    endIndex = i
                } else {
                    break
                }
            }

            // If we didn't move, advance by at least one step to avoid infinite loop
            if endIndex == currentDayStartIndex && currentDayStartIndex + 1 < steps.count {
                endIndex = currentDayStartIndex + 1
            }

            let endCoord = steps[endIndex].0
            let endMiles = steps[endIndex].cumulativeMiles
            let legMiles = endMiles - startMiles

            let startPlace = dayIndex == 1
                ? origin
                : Waypoint(title: formatPlaceName(startCoord), coordinate: startCoord)
            let endPlace = endIndex == steps.count - 1
                ? destination
                : Waypoint(title: formatPlaceName(endCoord), coordinate: endCoord)

            let driveMinutes = Int((legMiles / averageMilesPerHour) * 60)
            let legPolyline = subPolyline(from: fullPolyline, startIndex: currentDayStartIndex, endIndex: endIndex)

            let leg = TripLeg(
                dayIndex: dayIndex,
                startPlace: startPlace,
                endPlace: endPlace,
                distanceMiles: legMiles,
                driveDurationMinutes: max(1, driveMinutes),
                polyline: legPolyline
            )
            legs.append(leg)

            if endIndex >= steps.count - 1 { break }
            currentDayStartIndex = endIndex
            currentDayStartMiles = endMiles
            dayIndex += 1
        }

        return legs
    }

    /// Convert max hours per day to approximate max miles (for "flexible" or hours-based preference).
    func maxMiles(from preference: DailyDrivingPreference) -> Int? {
        if let miles = preference.maxMilesPerDay { return miles }
        if let hours = preference.maxHoursPerDay {
            return Int(hours * averageMilesPerHour)
        }
        return nil
    }

    private func formatPlaceName(_ coord: CLLocationCoordinate2D) -> String {
        String(format: "%.2f°, %.2f°", coord.latitude, coord.longitude)
    }

    private func subPolyline(from polyline: MKPolyline, startIndex: Int, endIndex: Int) -> MKPolyline? {
        let count = polyline.pointCount
        guard startIndex >= 0, endIndex < count, startIndex < endIndex else { return nil }
        let length = endIndex - startIndex + 1
        let points = UnsafeMutablePointer<CLLocationCoordinate2D>.allocate(capacity: length)
        let source = UnsafeMutablePointer<CLLocationCoordinate2D>.allocate(capacity: count)
        polyline.getCoordinates(source, range: NSRange(location: 0, length: count))
        for i in 0 ..< length {
            points[i] = source[startIndex + i]
        }
        source.deallocate()
        let sub = MKPolyline(coordinates: points, count: length)
        points.deallocate()
        return sub
    }
}

// MARK: - Rebalance trip to a new number of days (for Route Overview editing)
@MainActor
struct TripRecalculator {
    static func recalculate(trip: Trip, numberOfDays: Int) async -> Trip? {
        guard numberOfDays >= 1 else { return nil }
        let directions = DirectionsService()
        let calculator = TripLegCalculator()
        let poi = POISearchService()
        guard let (steps, poly) = await directions.routeStepsWithDistances(from: trip.origin, to: trip.destination) else { return nil }
        let totalMiles = steps.last?.cumulativeMiles ?? 0
        guard totalMiles > 0 else { return nil }
        let maxMiles = Int(ceil(totalMiles / Double(numberOfDays)))
        let legs = calculator.splitIntoLegs(
            steps: steps,
            fullPolyline: poly,
            origin: trip.origin,
            destination: trip.destination,
            maxMilesPerDay: maxMiles
        )
        var newTrip = trip
        newTrip.legs = legs
        for i in newTrip.legs.indices {
            let coord = newTrip.legs[i].endPlace.coordinate
            newTrip.legs[i].suggestedHotel = (await poi.fetchHotels(near: coord, limit: 1)).first
            newTrip.legs[i].suggestedDinner = (await poi.fetchRestaurants(near: coord, limit: 1)).first
        }
        return newTrip
    }
}
