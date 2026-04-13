// AuraWalk/Presentation/ViewModels/StatsViewModel.swift
import Observation
import Foundation

@MainActor
@Observable
final class StatsViewModel {
    var records: [DailyStepRecord] = []
    var levelUpHistory: [LevelUpHistory] = []
    var isLoading = false

    private let stepRepo: StepRepositoryProtocol
    private let characterRepo: CharacterRepositoryProtocol

    init(stepRepo: StepRepositoryProtocol, characterRepo: CharacterRepositoryProtocol) {
        self.stepRepo = stepRepo
        self.characterRepo = characterRepo
    }

    func onAppear() async {
        isLoading = true
        defer { isLoading = false }
        let to = Date.now
        let from = Calendar.current.date(byAdding: .day, value: -30, to: to)!
        records = (try? await stepRepo.fetchRecords(from: from, to: to)) ?? []
        levelUpHistory = (try? await characterRepo.fetchLevelUpHistory()) ?? []
    }

    var totalSteps: Int { records.reduce(0) { $0 + $1.steps } }
    var averageSteps: Int { records.isEmpty ? 0 : totalSteps / records.count }
    var bestDay: DailyStepRecord? { records.max(by: { $0.steps < $1.steps }) }
}
