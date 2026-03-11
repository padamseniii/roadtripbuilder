import MapKit
import SwiftUI

struct LocationSearchView: View {
    let title: String
    @Binding var query: String
    let completions: [MKLocalSearchCompletion]
    let onSelect: (MKLocalSearchCompletion) -> Void
    let onEditingChanged: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            TextField("City or address", text: $query)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .onChange(of: query) { _, _ in onEditingChanged() }
            Text("Type and pick from the list.")
                .font(.caption)
                .foregroundStyle(.tertiary)

            if !completions.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(completions.prefix(5).enumerated()), id: \.offset) { _, c in
                        Button {
                            onSelect(c)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(c.title)
                                    if !c.subtitle.isEmpty {
                                        Text(c.subtitle)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 8)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else if !query.isEmpty {
                Text("No results for \"\(query)\". Try a city name or full address.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
