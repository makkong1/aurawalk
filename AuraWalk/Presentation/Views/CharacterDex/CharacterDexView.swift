// AuraWalk/Presentation/Views/CharacterDex/CharacterDexView.swift
import SwiftUI
import Lottie

struct CharacterDexView: View {
    @State var viewModel: CharacterDexViewModel
    let stages = ["새싹", "성장", "각성", "진화", "전설"]

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#1a1a2e").ignoresSafeArea()
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(0..<5) { stage in
                            let isUnlocked = viewModel.unlockedStages.contains(stage)
                            VStack(spacing: 8) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(isUnlocked ? Color(hex: "#5856d6").opacity(0.2) : Color.white.opacity(0.05))
                                        .frame(height: 120)
                                    if isUnlocked {
                                        LottieView(animation: .named(viewModel.lottieFile(for: stage)))
                                            .playing(loopMode: .loop)
                                            .frame(width: 80, height: 80)
                                    } else {
                                        Image(systemName: "lock.fill")
                                            .foregroundColor(.white.opacity(0.2))
                                            .font(.system(size: 32))
                                    }
                                }
                                Text(stages[stage])
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(isUnlocked ? .white : .white.opacity(0.3))
                                Text("Lv.\(stage * 10)+")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.4))
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("캐릭터 도감")
            .task { await viewModel.onAppear() }
        }
    }
}
