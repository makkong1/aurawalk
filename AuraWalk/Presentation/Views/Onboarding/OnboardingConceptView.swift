// AuraWalk/Presentation/Views/Onboarding/OnboardingConceptView.swift
import SwiftUI

struct OnboardingConceptView: View {
    var onNext: () -> Void
    @State private var showCharacterPick = false

    var body: some View {
        if showCharacterPick {
            OnboardingCharacterPickView(onNext: onNext)
        } else {
            ZStack {
                Color(hex: "#1a1a2e").ignoresSafeArea()
                VStack(spacing: 32) {
                    Spacer()
                    Text("🚶")
                        .font(.system(size: 80))
                    Text("걸음 수가\n캐릭터를 키운다")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Text("매일 걷는 발걸음이\nEXP가 되어 캐릭터가 성장해요")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                    Spacer()
                    Button("시작하기") { showCharacterPick = true }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(hex: "#5856d6"))
                        .font(.system(size: 18, weight: .semibold))
                        .padding(.bottom, 48)
                }
                .padding(.horizontal, 32)
            }
        }
    }
}
