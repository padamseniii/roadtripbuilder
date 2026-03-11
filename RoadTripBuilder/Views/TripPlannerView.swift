import SwiftUI

struct TripPlannerView: View {
    var buildTrip: (Trip) -> Void
    @StateObject private var viewModel = TripPlannerViewModel()
    @State private var step = 1

    var body: some View {
        NavigationStack {
            Form {
                if step == 1 {
                    Section("Your route") {
                        LocationSearchView(
                            title: "Leaving from",
                            query: $viewModel.originQuery,
                            completions: viewModel.locationCompletions,
                            onSelect: { c in Task { await viewModel.selectOrigin(c) } },
                            onEditingChanged: { viewModel.startOriginSearch() }
                        )
                        LocationSearchView(
                            title: "Going to",
                            query: $viewModel.destinationQuery,
                            completions: viewModel.locationCompletions,
                            onSelect: { c in Task { await viewModel.selectDestination(c) } },
                            onEditingChanged: { viewModel.startDestinationSearch() }
                        )
                    }
                } else {
                    Section("A few quick choices") {
                        Picker("How far do you want to drive each day?", selection: $viewModel.drivingStyle) {
                            ForEach(TripPlannerViewModel.DrivingStyle.allCases) { style in
                                Text(style.displayTitle).tag(style)
                            }
                        }
                        Toggle("When are you leaving?", isOn: $viewModel.useStartDate)
                        if viewModel.useStartDate {
                            DatePicker("Leave date", selection: $viewModel.startDate, displayedComponents: .date)
                        }
                        Picker("I'd like to arrive by", selection: $viewModel.arrivalPreference) {
                            ForEach(ArrivalPreference.allCases) { p in
                                Text(p.rawValue).tag(p)
                            }
                        }
                    }

                    Section("About your dog") {
                        Picker("Size", selection: $viewModel.dogProfile.size) {
                            ForEach(DogProfile.SizeCategory.allCases) { s in
                                Text(s.rawValue).tag(s)
                            }
                        }
                        .help("Size helps us find hotels that allow your pup.")
                        Picker("Energy", selection: $viewModel.dogProfile.energy) {
                            ForEach(DogProfile.EnergyLevel.allCases) { e in
                                Text(e.rawValue).tag(e)
                            }
                        }
                        .help("Energy helps us suggest comfy days.")
                        TextField("Anything we should know? (e.g. no stairs)", text: $viewModel.dogProfile.constraints)
                    }
                }

                if let err = viewModel.buildError {
                    Section {
                        Text(err)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Plan your trip")
            .toolbar {
                if step == 1 {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Next") {
                            step = 2
                        }
                        .disabled(viewModel.origin == nil || viewModel.destination == nil)
                        .accessibilityLabel("Next, set driving and dog preferences")
                    }
                } else {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Back") {
                            step = 1
                        }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Button("Plan my route") {
                            Task {
                                if let trip = await viewModel.buildTrip() {
                                    buildTrip(trip)
                                }
                            }
                        }
                        .disabled(viewModel.isBuilding)
                        .accessibilityLabel("Plan my route")
                    }
                }
            }
            .overlay {
                if viewModel.isBuilding {
                    VStack(spacing: 8) {
                        ProgressView()
                        Text("Building route…")
                        Text("Finding dog-friendly stops for each day.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
}
