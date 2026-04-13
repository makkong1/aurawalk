// AuraWalk/Presentation/Views/Home/HomeView.swift
import SwiftUI
import Lottie

struct HomeView: View {
    @State var viewModel: HomeViewModel

    var body: some View {
        ZStack {
            Color(hex: "#1a1a2e").ignoresSafeArea()

            VStack(spacing: 0) {
                // 레벨 & 이름
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Lv.\(viewModel.character?.level ?? 1)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#5856d6"))
                        Text(viewModel.character?.name ?? "Aurora")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Text("\(viewModel.todaySteps.formatted()) 걸음")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                Spacer()

                // Lottie 캐릭터
                LottieView(animation: .named(viewModel.lottieFileName))
                    .playing(loopMode: .loop)
                    .frame(width: 240, height: 240)

                Spacer()

                // EXP 바
                VStack(spacing: 8) {
                    HStack {
                        Text("EXP")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white.opacity(0.5))
                        Spacer()
                        Text("\(viewModel.character?.currentEXP ?? 0) / \(EXPEngine().requiredEXP(for: viewModel.character?.level ?? 1))")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    ProgressView(value: viewModel.expProgress)
                        .tint(Color(hex: "#5856d6"))
                        .scaleEffect(x: 1, y: 2)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .task { await viewModel.onAppear() }
        .fullScreenCover(isPresented: $viewModel.showLevelUp) {
            if let result = viewModel.levelUpResult {
                LevelUpView(result: result) {
                    viewModel.showLevelUp = false
                }
            }
        }
    }
}
