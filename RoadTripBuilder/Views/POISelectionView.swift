import SwiftUI

/// Presents a list of POIs (e.g. hotel or restaurant alternatives) for the user to pick one.
struct POISelectionView: View {
    let title: String
    let places: [Place]
    let category: PlaceCategory
    let onSelect: (Place) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(places, id: \.id) { place in
                Button {
                    onSelect(place)
                    dismiss()
                } label: {
                    PlaceRowView(place: place, category: category)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}
