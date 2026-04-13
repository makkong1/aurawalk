// AuraWalk/Presentation/Views/Onboarding/OnboardingCharacterPickView.swift
import SwiftUI

struct OnboardingCharacterPickView: View {
    var onNext: () -> Void
    @State private var showHealthKit = false

    var body: some View {
        if showHealthKit {
            OnboardingHealthKitView(onNext: onNext)
        } else {
            ZStack {
                Color(hex: "#1a1a2e").ignoresSafeArea()
                VStack(spacing: 32) {
                    Spacer()
                    Text("캐릭터를 선택하세요")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    // MVP: 단일 계열 캐릭터
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(hex: "#5856d6").opacity(0.3))
                            .frame(width: 160, height: 160)
                        Text("✨")
                            .font(.system(size: 64))
                    }
                    Text("Aurora")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                    Text("신비로운 빛의 존재")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Button("Aurora 선택") { showHealthKit = true }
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
