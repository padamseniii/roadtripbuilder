import SwiftUI

struct TripLegDetailView: View {
    let leg: TripLeg
    let legIndex: Int
    @Binding var trip: Trip
    @State private var presentedPlace: Place?
    @State private var hotelAlternatives: [Place] = []
    @State private var dinnerAlternatives: [Place] = []
    @State private var currentHotelIndex = 0
    @State private var currentDinnerIndex = 0

    private var currentHotel: Place? {
        if let alt = leg.suggestedHotel, hotelAlternatives.isEmpty { return alt }
        return hotelAlternatives.isEmpty ? leg.suggestedHotel : hotelAlternatives[safe: currentHotelIndex] ?? hotelAlternatives.first
    }

    private var currentDinner: Place? {
        if let alt = leg.suggestedDinner, dinnerAlternatives.isEmpty { return alt }
        return dinnerAlternatives.isEmpty ? leg.suggestedDinner : dinnerAlternatives[safe: currentDinnerIndex] ?? dinnerAlternatives.first
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Day \(leg.dayIndex): You'll drive from \(leg.startPlace.title) to \(leg.endPlace.title) (\(leg.driveDurationFormatted), \(String(format: "%.0f", leg.distanceMiles)) miles). Here's where we suggest you stay and eat.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section("Where you'll stay") {
                if let hotel = currentHotel {
                    PlaceRowView(place: hotel, category: .hotel)
                        .contentShape(Rectangle())
                        .onTapGesture { presentedPlace = hotel }
                    if hotelAlternatives.count > 1 {
                        HStack {
                            Text("Not quite right? Tap for another suggestion.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    }
                    HStack {
                        if hotelAlternatives.count > 1 {
                            Button { cycleHotel(-1) } label: { Image(systemName: "chevron.left") }
                                .accessibilityLabel("Previous hotel option")
                            Text("\(currentHotelIndex + 1) of \(hotelAlternatives.count)")
                            Button { cycleHotel(1) } label: { Image(systemName: "chevron.right") }
                                .accessibilityLabel("Next hotel option")
                        }
                        Spacer()
                        Button(leg.isHotelLocked ? "You're staying here" : "Keep this hotel") {
                            lockHotel()
                        }
                        .disabled(leg.isHotelLocked)
                        .font(.caption)
                        .accessibilityLabel(leg.isHotelLocked ? "You're staying here" : "Keep this hotel")
                        .accessibilityHint("We'll keep this choice when you change your trip")
                    }
                } else {
                    Text("We're still finding dog-friendly hotels near \(leg.endPlace.title). Check back or pick a spot on the map.")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Where to eat") {
                if let dinner = currentDinner {
                    PlaceRowView(place: dinner, category: .restaurant)
                        .contentShape(Rectangle())
                        .onTapGesture { presentedPlace = dinner }
                    if dinnerAlternatives.count > 1 {
                        HStack {
                            Text("Not quite right? Tap for another suggestion.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    }
                    if dinnerAlternatives.count > 1 {
                        HStack {
                            Button { cycleDinner(-1) } label: { Image(systemName: "chevron.left") }
                                .accessibilityLabel("Previous dinner option")
                            Text("\(currentDinnerIndex + 1) of \(dinnerAlternatives.count)")
                            Button { cycleDinner(1) } label: { Image(systemName: "chevron.right") }
                                .accessibilityLabel("Next dinner option")
                        }
                    }
                } else {
                    Text("We're still finding dog-friendly dinner spots near \(leg.endPlace.title).")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Day \(leg.dayIndex)")
        .sheet(item: $presentedPlace) { place in
            PlaceDetailSheet(place: place)
        }
        .task {
            await loadAlternatives()
        }
    }

    private func loadAlternatives() async {
        let poi = POISearchService()
        hotelAlternatives = await poi.fetchHotels(near: leg.endPlace.coordinate, limit: 5)
        dinnerAlternatives = await poi.fetchRestaurants(near: leg.endPlace.coordinate, limit: 3)
        if hotelAlternatives.isEmpty, let h = leg.suggestedHotel {
            hotelAlternatives = [h]
        }
        if dinnerAlternatives.isEmpty, let d = leg.suggestedDinner {
            dinnerAlternatives = [d]
        }
    }

    private func cycleHotel(_ delta: Int) {
        guard !hotelAlternatives.isEmpty else { return }
        currentHotelIndex = (currentHotelIndex + delta + hotelAlternatives.count) % hotelAlternatives.count
        updateLegHotel(currentHotel)
    }

    private func cycleDinner(_ delta: Int) {
        guard !dinnerAlternatives.isEmpty else { return }
        currentDinnerIndex = (currentDinnerIndex + delta + dinnerAlternatives.count) % dinnerAlternatives.count
        updateLegDinner(currentDinner)
    }

    private func lockHotel() {
        guard legIndex < trip.legs.count else { return }
        var copy = trip
        copy.legs[legIndex].isHotelLocked = true
        if let h = currentHotel {
            copy.legs[legIndex].suggestedHotel = h
        }
        trip = copy
    }

    private func updateLegHotel(_ place: Place?) {
        guard legIndex < trip.legs.count else { return }
        var copy = trip
        copy.legs[legIndex].suggestedHotel = place
        trip = copy
    }

    private func updateLegDinner(_ place: Place?) {
        guard legIndex < trip.legs.count else { return }
        var copy = trip
        copy.legs[legIndex].suggestedDinner = place
        trip = copy
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
