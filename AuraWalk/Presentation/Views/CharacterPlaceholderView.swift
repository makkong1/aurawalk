// AuraWalk/Presentation/Views/CharacterPlaceholderView.swift
// Lottie 파일 준비 전 임시 캐릭터 뷰
import SwiftUI

struct CharacterPlaceholderView: View {
    let animationName: String
    var size: CGFloat = 240

    private var emoji: String {
        switch animationName {
        case "character_walk":    return "🚶"
        case "character_levelup": return "⭐️"
        case "character_evolve":  return "✨"
        case "character_sleep":   return "😴"
        default:                  return "🌟"
        }
    }

    private var glowColor: Color {
        switch animationName {
        case "character_levelup", "character_evolve": return Color(hex: "#5856d6")
        default: return Color(hex: "#5856d6").opacity(0.4)
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(glowColor.opacity(0.15))
                .frame(width: size, height: size)
            Circle()
                .fill(glowColor.opacity(0.08))
                .frame(width: size * 0.75, height: size * 0.75)
            Text(emoji)
                .font(.system(size: size * 0.42))
        }
        .frame(width: size, height: size)
    }
}
