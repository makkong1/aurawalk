// AuraWalk/Presentation/Views/ShareCard/ShareCardView.swift
import SwiftUI

struct ShareCardView: View {
    let level: Int
    @State private var isSharing = false
    private let engine = ShareCardEngine()

    var body: some View {
        ZStack {
            Color(hex: "#1a1a2e").ignoresSafeArea()
            VStack(spacing: 24) {
                Text("공유 카드")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)

                // 미리보기
                ZStack {
                    LinearGradient(
                        colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e")],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    VStack(spacing: 12) {
                        Text("Level \(level) 달성! 🎉")
                            .font(.system(size: 24, weight: .bold)).foregroundColor(.white)
                        Text("AuraWalk")
                            .font(.system(size: 14)).foregroundColor(.white.opacity(0.4))
                    }
                }
                .frame(width: 280, height: 280)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                Button("Instagram / 카카오톡으로 공유") {
                    Task { @MainActor in
                        guard let image = engine.generateCard(
                            level: level, characterName: "Aurora", totalSteps: 0
                        ) else { return }
                        guard let vc = UIApplication.shared.connectedScenes
                            .compactMap({ $0 as? UIWindowScene })
                            .first?.windows.first?.rootViewController else { return }
                        engine.share(image: image, from: vc)
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(hex: "#34c759"))
                .font(.system(size: 16, weight: .semibold))
            }
            .padding(32)
        }
    }
}
