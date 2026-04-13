// AuraWalk/Presentation/Views/Settings/HealthKitReRequestView.swift
import SwiftUI

struct HealthKitReRequestView: View {
    var onDismiss: () -> Void
    private let source = HealthKitSource()

    var body: some View {
        ZStack {
            Color(hex: "#1a1a2e").ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()
                Text("⚠️").font(.system(size: 56))
                Text("걸음 수 접근 권한이 없어요")
                    .font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                Text("설정 앱 → 건강 → 데이터 접근 및 기기 → AuraWalk에서\n걸음 수를 켜주세요.")
                    .font(.system(size: 15)).foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                Button("설정 앱 열기") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                .buttonStyle(.borderedProminent).tint(Color(hex: "#34c759"))
                Button("나중에") { onDismiss() }
                    .foregroundColor(.white.opacity(0.4))
                Spacer()
            }
            .padding(.horizontal, 32)
        }
    }
}
