import SwiftUI
import UIKit

struct TripListView: View {
    let trip: Trip
    var onDismiss: () -> Void
    @State private var expandedDays: Set<Int> = Set(0 ..< 100)
    @State private var showShare = false
    @State private var shareText = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Here's your full plan. Share it with a friend or save it for later.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("\(trip.origin.title) → \(trip.destination.title)")
                        .font(.headline)
                    Text("\(trip.numberOfDays) days · \(String(format: "%.0f", trip.totalDistanceMiles)) miles")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                ForEach(trip.legs, id: \.id) { leg in
                    Section {
                        DisclosureGroup(
                            isExpanded: Binding(
                                get: { expandedDays.contains(leg.dayIndex) },
                                set: { if $0 { expandedDays.insert(leg.dayIndex) } else { expandedDays.remove(leg.dayIndex) } }
                            )
                        ) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Day \(leg.dayIndex)")
                                    .font(.subheadline.bold())
                                Text("\(leg.startPlace.title) → \(leg.endPlace.title)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text("\(leg.driveDurationFormatted) · \(String(format: "%.0f", leg.distanceMiles)) miles")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if let hotel = leg.suggestedHotel {
                                    Label(hotel.name, systemImage: "bed.double.fill")
                                        .font(.caption)
                                }
                                if let dinner = leg.suggestedDinner {
                                    Label(dinner.name, systemImage: "fork.knife")
                                        .font(.caption)
                                }
                            }
                            .padding(.vertical, 4)
                        } label: {
                            Text("Day \(leg.dayIndex) – \(leg.endPlace.title)")
                                .font(.headline)
                        }
                    }
                }
            }
            .navigationTitle("Trip summary")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        onDismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Share plan") {
                        shareText = buildShareText()
                        showShare = true
                    }
                    .accessibilityLabel("Share plan")
                }
            }
            .sheet(isPresented: $showShare) {
                if !shareText.isEmpty {
                    ShareSheet(items: [shareText])
                }
            }
        }
    }

    private func buildShareText() -> String {
        var lines: [String] = []
        lines.append("My dog-friendly road trip: \(trip.origin.title) to \(trip.destination.title)")
        lines.append("\(trip.numberOfDays) days · \(String(format: "%.0f", trip.totalDistanceMiles)) miles")
        lines.append("")
        for leg in trip.legs {
            lines.append("Night \(leg.dayIndex): \(leg.startPlace.title) → \(leg.endPlace.title)")
            lines.append("  Drive: \(leg.driveDurationFormatted), \(String(format: "%.0f", leg.distanceMiles)) miles")
            if let h = leg.suggestedHotel {
                lines.append("  Stay: \(h.name)\(h.dogPolicy.notes.isEmpty ? "" : " – \(h.dogPolicy.notes)")")
            }
            if let d = leg.suggestedDinner {
                lines.append("  Dinner: \(d.name)")
            }
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
