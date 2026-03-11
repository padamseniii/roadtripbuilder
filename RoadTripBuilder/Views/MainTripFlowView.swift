import SwiftUI

/// Root container after onboarding: Trip Setup until a trip is built, then Route Overview with navigation to Leg Detail and Summary.
struct MainTripFlowView: View {
    @State private var trip: Trip?

    var body: some View {
        Group {
            if let _ = trip {
                NavigationStack {
                    TripDetailView(trip: $trip)
                }
            } else {
                TripPlannerView(buildTrip: { trip = $0 })
            }
        }
        .animation(.easeInOut(duration: 0.25), value: trip != nil)
    }
}
