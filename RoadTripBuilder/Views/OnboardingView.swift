import SwiftUI

struct OnboardingView: View {
    var onComplete: () -> Void
    @State private var page = 0
    @AppStorage("defaultDrivingStyle") private var defaultDrivingStyle = "medium"
    @State private var selectedDrivingStyle = "medium"

    private let drivingOptions = [
        ("shortDays", "Short days (about 3–4 hours)"),
        ("medium", "Medium (about 5–6 hours)"),
        ("longDays", "Long days (about 7+ hours)"),
    ]

    private let cards: [(title: String, body: String)] = [
        ("Plan a road trip you and your dog will love", "We'll suggest where to drive each day, where to sleep, and where to eat—all dog-friendly."),
        ("Dog-friendly stays & dinner", "Every night: a dog-friendly hotel. Every day: a dog-friendly dinner spot. No more guessing if pups are welcome."),
        ("You're in control", "Choose how far you want to drive each day, keep your favorite stops, and open booking links when you're ready."),
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button("I'll explore") {
                    onComplete()
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .padding()
                .accessibilityLabel("I'll explore")
                .accessibilityHint("Skip onboarding")
            }

            TabView(selection: $page) {
                ForEach(Array(cards.enumerated()), id: \.offset) { index, card in
                    OnboardingCardView(
                        card: card,
                        isLastCard: index == cards.count - 1,
                        drivingOptions: drivingOptions,
                        selectedDrivingStyle: $selectedDrivingStyle
                    )
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .automatic))

            Button(action: {
                if page < cards.count - 1 {
                    page += 1
                } else {
                    defaultDrivingStyle = selectedDrivingStyle
                    onComplete()
                }
            }) {
                Text(page < cards.count - 1 ? "Next" : "Get started")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct OnboardingCardView: View {
    let card: (title: String, body: String)
    let isLastCard: Bool
    let drivingOptions: [(String, String)]
    @Binding var selectedDrivingStyle: String

    var body: some View {
        VStack(spacing: 24) {
            Text(card.title)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
            Text(card.body)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            if isLastCard {
                drivingPreferenceSection
            }
        }
        .padding(.horizontal, 32)
    }

    private var drivingPreferenceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("How far do you like to drive in one day?")
                .font(.subheadline.weight(.medium))
            ForEach(drivingOptions, id: \.0) { value, label in
                Button {
                    selectedDrivingStyle = value
                } label: {
                    HStack {
                        Text(label)
                            .foregroundStyle(.primary)
                        Spacer()
                        if selectedDrivingStyle == value {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Color.blue)
                        }
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(selectedDrivingStyle == value ? Color.blue.opacity(0.15) : Color(.secondarySystemFill))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 8)
    }
}
