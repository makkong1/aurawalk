// AuraWalk/Domain/ShareCardEngine.swift
import SwiftUI
import UIKit

final class ShareCardEngine {

    @MainActor
    func generateCard(level: Int, characterName: String, totalSteps: Int) -> UIImage? {
        let renderer = ImageRenderer(content: ShareCardContent(
            level: level,
            characterName: characterName,
            totalSteps: totalSteps
        ))
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage
    }

    @MainActor
    func share(image: UIImage, from viewController: UIViewController) {
        let activity = UIActivityViewController(
            activityItems: [image],
            applicationActivities: nil
        )
        viewController.present(activity, animated: true)
    }
}

// 공유 카드 SwiftUI 뷰 (ImageRenderer 대상)
private struct ShareCardContent: View {
    let level: Int
    let characterName: String
    let totalSteps: Int

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            VStack(spacing: 12) {
                Text("Level \(level) 달성! 🎉")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text(characterName)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                Text("\(totalSteps.formatted()) 걸음")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
                Text("AuraWalk")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(32)
        }
        .frame(width: 400, height: 400)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
