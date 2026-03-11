import SwiftUI

struct PlaceDetailSheet: View {
    let place: Place
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(place.name)
                        .font(.title2.bold())
                    if let rating = place.rating {
                        Label(String(format: "%.1f", rating), systemImage: "star.fill")
                            .foregroundStyle(.yellow)
                    }
                    if let level = place.priceLevel {
                        Text(String(repeating: "$", count: level))
                            .foregroundStyle(.secondary)
                    }
                    if let addr = place.address {
                        Text(addr)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Good to know for your dog") {
                    if place.dogPolicy.allowed {
                        Label("Dogs welcome", systemImage: "pawprint.fill")
                            .foregroundStyle(.green)
                    }
                    if let fee = place.dogPolicy.feeDollars {
                        Label("Pet fee: $\(fee) per night", systemImage: "dollarsign")
                    }
                    if let limit = place.dogPolicy.sizeLimitLbs {
                        Label("Dogs under \(limit) lbs welcome", systemImage: "scalemass")
                    }
                    if !place.dogPolicy.notes.isEmpty {
                        Text(place.dogPolicy.notes)
                    }
                    if !place.dogPolicy.isConfirmed {
                        Text("We couldn't confirm dog policy with this place—worth calling ahead.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if let url = place.externalBookingURL {
                    Section {
                        Link(destination: url) {
                            Label("Book this stay", systemImage: "safari")
                        }
                        .accessibilityLabel("Book this stay")
                        .accessibilityHint("Opens the hotel's website")
                        Text("You'll book on the hotel's website. We don't handle payments.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else if place.category == .restaurant {
                    Section {
                        Text("Call or check their website for hours and reservations.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(place.category == .hotel ? "Your stay: \(place.name)" : "Dinner spot: \(place.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct PlaceRowView: View {
    let place: Place
    let category: PlaceCategory

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(place.name)
                .font(.headline)
            if let rating = place.rating {
                Text(String(format: "%.1f", rating))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if place.dogPolicy.feeDollars != nil || place.dogPolicy.sizeLimitLbs != nil {
                HStack(spacing: 6) {
                    if let fee = place.dogPolicy.feeDollars {
                        Text("$\(fee) pet fee")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    if let limit = place.dogPolicy.sizeLimitLbs {
                        Text("≤\(limit) lbs")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}
