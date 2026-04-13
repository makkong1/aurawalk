// AuraWalk/Presentation/Views/Settings/SettingsView.swift
import SwiftUI

struct SettingsView: View {
    @State var viewModel: SettingsViewModel
    @State private var showWidgetOnboarding = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#1a1a2e").ignoresSafeArea()
                List {
                    Section("알림") {
                        Toggle("걷기 독려 알림", isOn: Binding(
                            get: { viewModel.notificationsEnabled },
                            set: { _ in viewModel.toggleNotifications() }
                        ))
                        .listRowBackground(Color.white.opacity(0.07))
                        .foregroundColor(.white)
                    }

                    Section("위젯") {
                        Button("위젯 추가 방법 보기") { showWidgetOnboarding = true }
                            .foregroundColor(Color(hex: "#5856d6"))
                    }
                    .listRowBackground(Color.white.opacity(0.07))

                    Section("프리미엄") {
                        if viewModel.isPremium {
                            Label("프리미엄 구독 중", systemImage: "checkmark.seal.fill")
                                .foregroundColor(Color(hex: "#5856d6"))
                        } else {
                            ForEach(viewModel.products, id: \.id) { product in
                                Button("\(product.displayName) — \(product.displayPrice)") {
                                    Task { @MainActor in
                                        try? await viewModel.purchase(product)
                                    }
                                }
                                .foregroundColor(Color(hex: "#5856d6"))
                            }
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.07))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("설정")
            .task { @MainActor in
                await viewModel.onAppear()
            }
            .sheet(isPresented: $showWidgetOnboarding) {
                WidgetOnboardingView { showWidgetOnboarding = false }
            }
        }
    }
}
