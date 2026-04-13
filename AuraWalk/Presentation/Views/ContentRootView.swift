// AuraWalk/Presentation/Views/ContentRootView.swift
import SwiftUI

enum AppPhase {
    case splash, onboarding, main
}

struct ContentRootView: View {
    @State private var phase: AppPhase = .splash
    private let hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "onboardingDone")

    var body: some View {
        switch phase {
        case .splash:
            SplashView {
                phase = hasCompletedOnboarding ? .main : .onboarding
            }
        case .onboarding:
            OnboardingConceptView {
                phase = .main
                UserDefaults.standard.set(true, forKey: "onboardingDone")
            }
        case .main:
            MainTabView()
        }
    }
}
