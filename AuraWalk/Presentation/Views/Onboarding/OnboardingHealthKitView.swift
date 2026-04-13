// AuraWalk/Presentation/Views/Onboarding/OnboardingHealthKitView.swift
import SwiftUI

struct OnboardingHealthKitView: View {
    var onNext: () -> Void
    @State private var isRequesting = false
    private let healthKitSource = HealthKitSource()

    var body: some View {
        ZStack {
            Color(hex: "#1a1a2e").ignoresSafeArea()
            VStack(spacing: 32) {
                Spacer()
                Text("❤️")
                    .font(.system(size: 72))
                Text("걸음 수 읽기 권한")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                Text("캐릭터 성장을 위해\nHealthKit 걸음 수 접근이 필요해요.\n건강 데이터는 기기 밖으로 나가지 않아요.")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                Spacer()
                Button(isRequesting ? "권한 요청 중..." : "권한 허용하기") {
                    Task { @MainActor in
                        isRequesting = true
                        try? await healthKitSource.requestAuthorization()
                        isRequesting = false
                        onNext()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(hex: "#34c759"))
                .disabled(isRequesting)
                .font(.system(size: 18, weight: .semibold))
                Button("나중에") { onNext() }
                    .foregroundColor(.white.opacity(0.4))
                    .padding(.bottom, 48)
            }
            .padding(.horizontal, 32)
        }
    }
}
