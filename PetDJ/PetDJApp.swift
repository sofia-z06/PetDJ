import SwiftUI

@main
struct PetDJApp: App {
    @AppStorage("isOnboardingDone") private var isOnboardingDone = false

    var body: some Scene {
        WindowGroup {
            if isOnboardingDone {
                ContentView()
            } else {
                OnboardingView(isOnboardingDone: $isOnboardingDone)
            }
        }
    }
}
