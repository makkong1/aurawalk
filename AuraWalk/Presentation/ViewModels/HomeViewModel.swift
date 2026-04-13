// AuraWalk/Presentation/ViewModels/HomeViewModel.swift
import Observation
import SwiftUI
import WidgetKit
import StoreKit

@Observable
final class HomeViewModel {
    // State
    var character: CharacterState?
    var todaySteps: Int = 0
    var isLoading: Bool = false
    var showLevelUp: Bool = false
    var showPremiumGate: Bool = false
    var levelUpResult: LevelUpResult?
    var errorMessage: String?

    // Dependencies
    private let characterRepo: CharacterRepositoryProtocol
    private let stepRepo: StepRepositoryProtocol
    private let expEngine: EXPEngine
    private let levelUpEngine: LevelUpEngine
    private let notificationEngine: NotificationEngine

    init(
        characterRepo: CharacterRepositoryProtocol,
        stepRepo: StepRepositoryProtocol,
        expEngine: EXPEngine = EXPEngine(),
        levelUpEngine: LevelUpEngine? = nil,
        notificationEngine: NotificationEngine = NotificationEngine()
    ) {
        self.characterRepo = characterRepo
        self.stepRepo = stepRepo
        self.expEngine = expEngine
        self.levelUpEngine = levelUpEngine ?? LevelUpEngine(expEngine: expEngine)
        self.notificationEngine = notificationEngine
    }

    // MARK: - Actions

    func onAppear() async {
        isLoading = true
        defer { isLoading = false }
        do {
            character = try await characterRepo.fetchCharacter()
            await syncSteps()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func syncSteps() async {
        do {
            todaySteps = try await stepRepo.fetchTodaySteps()
            await processEXP()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - EXP 처리

    private func processEXP() async {
        guard let character else { return }

        // 레벨 10 이상은 프리미엄 전용 (무료 유저는 게이트 표시)
        if character.level >= 10 {
            let isPremium = await checkPremiumStatus()
            if !isPremium {
                showPremiumGate = true
                return
            }
        }

        let streak = character.streakDays
        let newEXP = expEngine.calculateEXP(steps: todaySteps, streak: streak)
        character.currentEXP = newEXP
        character.totalEXP += newEXP

        // 레벨업 체크
        if let result = levelUpEngine.process(character: character) {
            let oldLevel = character.level
            levelUpEngine.apply(result: result, to: character)
            notificationEngine.notifyLevelUp(newLevel: character.level)

            let history = LevelUpHistory(
                fromLevel: oldLevel,
                toLevel: character.level,
                evolutionStage: character.evolutionStage,
                totalStepsAtEvent: todaySteps
            )
            try? await characterRepo.saveLevelUpHistory(history)

            levelUpResult = result
            showLevelUp = true
        }

        try? await characterRepo.update(character)
        syncWidgetData()
    }

    private func checkPremiumStatus() async -> Bool {
        for await result in Transaction.currentEntitlements {
            if case .verified = result { return true }
        }
        return false
    }

    private func syncWidgetData() {
        guard let character else { return }
        var shared = WidgetSharedData.load()
        shared.todaySteps = todaySteps
        shared.currentLevel = character.level
        shared.currentEXP = character.currentEXP
        shared.requiredEXP = expEngine.requiredEXP(for: character.level)
        shared.characterName = character.name
        shared.evolutionStage = character.evolutionStage
        shared.save()

        Task { @MainActor in
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    var expProgress: Double {
        guard let character else { return 0 }
        let required = expEngine.requiredEXP(for: character.level)
        return Double(character.currentEXP) / Double(required)
    }

    var lottieFileName: String {
        guard let character else { return "character_idle" }
        if todaySteps > 8000 { return "character_walk" }
        return "character_idle"
    }
}
