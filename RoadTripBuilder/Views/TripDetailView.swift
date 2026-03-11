import SwiftUI
import MapKit

struct TripDetailView: View {
    @Binding var trip: Trip?
    @State private var selectedLegIndex: Int?
    @State private var showSummary = false
    @State private var requestedDays: Int = 1
    @State private var isRecalculating = false

    var body: some View {
        Group {
            if let t = trip {
                detailContent(trip: t)
            } else {
                EmptyView()
            }
        }
    }

    private func detailContent(trip t: Trip) -> some View {
        VStack(spacing: 0) {
            RouteMapView(legs: t.legs, selectedLegIndex: selectedLegIndex)
                .frame(height: 220)

            if !t.legs.isEmpty {
                Text("Your trip in \(t.legs.count) days")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 8)
                Text("Each stretch is one day of driving. Tap a day below to see where you'll stay and eat.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.vertical, 4)
            }

            List {
                Section("Want more or fewer days?") {
                    Text("More days = shorter driving each day.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 12) {
                        Button {
                            if requestedDays > 1 { requestedDays -= 1 }
                        } label: {
                            Text("Fewer days")
                                .font(.subheadline.weight(.medium))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color(.secondarySystemFill))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(requestedDays <= 1 || isRecalculating)
                        .accessibilityLabel("Fewer days")
                        .accessibilityHint("Shorten trip by one day")
                        Text("\(requestedDays) days")
                            .font(.subheadline.weight(.semibold))
                            .frame(minWidth: 60)
                        Button {
                            if requestedDays < 20 { requestedDays += 1 }
                        } label: {
                            Text("More days")
                                .font(.subheadline.weight(.medium))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color(.secondarySystemFill))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(requestedDays >= 20 || isRecalculating)
                        .accessibilityLabel("More days")
                        .accessibilityHint("Lengthen trip by one day")
                    }
                    .frame(maxWidth: .infinity)
                    if isRecalculating {
                        HStack {
                            ProgressView()
                            Text("Recalculating…")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Text("Changing the number of days will update where we suggest you stay each night.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Section {
                ForEach(Array(t.legs.enumerated()), id: \.element.id) { index, leg in
                    NavigationLink(value: index) {
                        LegCardView(leg: leg)
                    }
                    .accessibilityLabel("Day \(leg.dayIndex), \(leg.startPlace.title) to \(leg.endPlace.title)")
                    .accessibilityHint("Tap to pick where you'll stay and eat")
                    .onTapGesture {
                        selectedLegIndex = index
                    }
                }
            }
            }
            .listStyle(.plain)
        }
        .navigationTitle("Your route")
        .onAppear {
            requestedDays = t.legs.count
        }
        .onChange(of: requestedDays) { _, newVal in
            guard newVal != t.legs.count, !isRecalculating else { return }
            Task {
                isRecalculating = true
                defer { isRecalculating = false }
                if let newTrip = await TripRecalculator.recalculate(trip: t, numberOfDays: newVal) {
                    trip = newTrip
                }
            }
        }
        .navigationDestination(for: Int.self) { index in
            if index >= 0, index < t.legs.count {
                TripLegDetailView(
                    leg: t.legs[index],
                    legIndex: index,
                    trip: Binding(
                        get: { trip ?? t },
                        set: { trip = $0 }
                    )
                )
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Trip summary") {
                    showSummary = true
                }
                .accessibilityLabel("Trip summary")
            }
        }
        .sheet(isPresented: $showSummary) {
            TripListView(trip: trip ?? t) {
                showSummary = false
            }
        }
    }
}

struct LegCardView: View {
    let leg: TripLeg

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Day \(leg.dayIndex)")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(leg.driveDurationFormatted)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text("\(leg.startPlace.title) → \(leg.endPlace.title)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            HStack(spacing: 8) {
                if leg.suggestedHotel != nil {
                    Label("Dog-friendly hotel", systemImage: "bed.double.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if leg.suggestedDinner != nil {
                    Label("Dog-friendly dinner", systemImage: "fork.knife")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Text("Tap to pick where you'll stay and where to eat.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }
}
