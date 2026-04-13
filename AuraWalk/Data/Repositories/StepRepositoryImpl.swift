// AuraWalk/Data/Repositories/StepRepositoryImpl.swift
import SwiftData
import Foundation

@MainActor
final class StepRepositoryImpl: StepRepositoryProtocol {
    private let context: ModelContext
    private let healthKitSource: HealthKitSource

    init(context: ModelContext, healthKitSource: HealthKitSource) {
        self.context = context
        self.healthKitSource = healthKitSource
    }

    func fetchSteps(for date: Date) async throws -> Int {
        try await healthKitSource.fetchSteps(for: date)
    }

    func saveRecord(_ record: DailyStepRecord) async throws {
        context.insert(record)
        try context.save()
    }

    func fetchRecords(from: Date, to: Date) async throws -> [DailyStepRecord] {
        let predicate = #Predicate<DailyStepRecord> { record in
            record.date >= from && record.date <= to
        }
        let descriptor = FetchDescriptor<DailyStepRecord>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func upsertTodayRecord(steps: Int, earnedEXP: Int, milestoneBonus: Int, streakMultiplier: Double) async throws {
        let today = Calendar.current.startOfDay(for: .now)
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let existing = try await fetchRecords(from: today, to: tomorrow)

        if let record = existing.first {
            // 기존 레코드 업데이트
            record.steps = steps
            record.earnedEXP = earnedEXP
            record.milestoneBonus = milestoneBonus
            record.streakMultiplier = streakMultiplier
        } else {
            let record = DailyStepRecord(
                date: today,
                steps: steps,
                earnedEXP: earnedEXP,
                milestoneBonus: milestoneBonus,
                streakMultiplier: streakMultiplier
            )
            context.insert(record)
        }
        try context.save()
    }
}
