// AuraWalk/Presentation/Views/MainTabView.swift
import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        TabView {
            HomeView(viewModel: makeHomeVM())
                .tabItem { Label("홈", systemImage: "house.fill") }

            StatsView(viewModel: makeStatsVM())
                .tabItem { Label("기록", systemImage: "chart.bar.fill") }

            CharacterDexView(viewModel: makeCharacterDexVM())
                .tabItem { Label("도감", systemImage: "book.fill") }

            SettingsView(viewModel: SettingsViewModel())
                .tabItem { Label("설정", systemImage: "gearshape.fill") }
        }
        .tint(Color(hex: "#5856d6"))
    }

    private func makeHomeVM() -> HomeViewModel {
        let hkSource = HealthKitSource()
        let charRepo = CharacterRepositoryImpl(context: context)
        let stepRepo = StepRepositoryImpl(context: context, healthKitSource: hkSource)
        return HomeViewModel(characterRepo: charRepo, stepRepo: stepRepo)
    }

    private func makeStatsVM() -> StatsViewModel {
        let hkSource = HealthKitSource()
        let charRepo = CharacterRepositoryImpl(context: context)
        let stepRepo = StepRepositoryImpl(context: context, healthKitSource: hkSource)
        return StatsViewModel(stepRepo: stepRepo, characterRepo: charRepo)
    }

    private func makeCharacterDexVM() -> CharacterDexViewModel {
        CharacterDexViewModel(characterRepo: CharacterRepositoryImpl(context: context))
    }
}
