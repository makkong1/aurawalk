// AuraWalk/Presentation/Views/Onboarding/SplashView.swift
import SwiftUI

struct SplashView: View {
    var onFinish: () -> Void

    var body: some View {
        ZStack {
            Color(hex: "#1a1a2e").ignoresSafeArea()
            VStack(spacing: 16) {
                Text("✨")
                    .font(.system(size: 72))
                Text("AuraWalk")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                Text("걷기가 RPG가 되는 순간")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(1.5))
            onFinish()
        }
    }
}
