// AuraWalk/Presentation/Views/Settings/WidgetOnboardingView.swift
import SwiftUI

struct WidgetOnboardingView: View {
    var onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color(hex: "#1a1a2e").ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()
                Text("🔲").font(.system(size: 56))
                Text("위젯으로 캐릭터 확인")
                    .font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                VStack(alignment: .leading, spacing: 12) {
                    Label("홈 화면 길게 누르기", systemImage: "hand.tap.fill")
                    Label("+ 버튼 탭", systemImage: "plus.circle.fill")
                    Label("AuraWalk 검색 후 추가", systemImage: "magnifyingglass")
                }
                .font(.system(size: 16)).foregroundColor(.white.opacity(0.8))
                Button("완료") { onDismiss() }
                    .buttonStyle(.borderedProminent).tint(Color(hex: "#5856d6"))
                Spacer()
            }
            .padding(.horizontal, 32)
        }
    }
}
