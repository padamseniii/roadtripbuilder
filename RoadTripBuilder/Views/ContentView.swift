import SwiftUI

struct ContentView: View {
    @AppStorage("onboardingCompleted") private var onboardingCompleted = false

    var body: some View {
        Group {
            if onboardingCompleted {
                MainTripFlowView()
            } else {
                OnboardingView(onComplete: {
                    onboardingCompleted = true
                })
            }
        }
    }
}
