// AuraWalk/Presentation/ViewModels/HomeViewModel.swift
import Observation
import SwiftUI
import WidgetKit
import StoreKit

@MainActor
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

    // 세션 내 캐시 — StoreKit 매번 조회 방지
    private var cachedIsPremium: Bool?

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

        // 레벨 10 이상은 프리미엄 전용 (세션 캐시로 StoreKit 중복 조회 방지)
        if character.level >= 10 {
            let isPremium = await checkPremiumStatus()
            if !isPremium {
                showPremiumGate = true
                return
            }
        }

        // 오늘 이미 처리된 걸음 수 조회 → 델타만 EXP 추가 (중복 누적 방지)
        let today = Calendar.current.startOfDay(for: .now)
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let existingRecords = (try? await stepRepo.fetchRecords(from: today, to: tomorrow)) ?? []
        let lastRecordedSteps = existingRecords.first?.steps ?? 0

        guard todaySteps > lastRecordedSteps else {
            syncWidgetData()
            return
        }

        let deltaSteps = todaySteps - lastRecordedSteps
        let streak = character.streakDays
        let deltaEXP = expEngine.calculateEXP(steps: deltaSteps, streak: streak)
        character.currentEXP += deltaEXP
        character.totalEXP += deltaEXP

        // 오늘 레코드 upsert
        let totalEXP = expEngine.calculateEXP(steps: todaySteps, streak: streak)
        try? await stepRepo.upsertTodayRecord(
            steps: todaySteps,
            earnedEXP: totalEXP,
            milestoneBonus: 0,
            streakMultiplier: min(1.0 + Double(streak) * 0.05, 1.5)
        )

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
        if let cached = cachedIsPremium { return cached }
        var result = false
        for await entitlement in Transaction.currentEntitlements {
            if case .verified = entitlement { result = true; break }
        }
        cachedIsPremium = result
        return result
    }

    private func syncWidgetData() {
        guard let character else { return }
        // 불필요한 load() 제거 — 직접 생성 후 저장
        WidgetSharedData(
            todaySteps: todaySteps,
            currentLevel: character.level,
            currentEXP: character.currentEXP,
            requiredEXP: expEngine.requiredEXP(for: character.level),
            characterName: character.name,
            evolutionStage: character.evolutionStage
        ).save()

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
        guard character != nil else { return "character_idle" }
        if todaySteps > 8000 { return "character_walk" }
        return "character_idle"
    }
}
