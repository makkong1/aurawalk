// AuraWalk/Presentation/Views/LevelUp/LevelUpView.swift
import SwiftUI

struct LevelUpView: View {
    let result: LevelUpResult
    var onDismiss: () -> Void
    @State private var showShareCard = false

    var body: some View {
        ZStack {
            Color(hex: "#1a1a2e").ignoresSafeArea()

            VStack(spacing: 24) {
                CharacterPlaceholderView(
                    animationName: result.didEvolve ? "character_evolve" : "character_levelup",
                    size: 200
                )

                Text(result.didEvolve ? "진화했다! ✨" : "레벨 업! 🎉")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)

                Text("Level \(result.newLevel)")
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundColor(Color(hex: "#5856d6"))

                HStack(spacing: 16) {
                    Button("공유하기") { showShareCard = true }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(hex: "#5856d6"))

                    Button("계속하기") { onDismiss() }
                        .buttonStyle(.bordered)
                        .tint(.white)
                }
            }
        }
        .sheet(isPresented: $showShareCard) {
            ShareCardView(level: result.newLevel)
        }
    }
}
