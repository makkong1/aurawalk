// AuraWalk/Data/Repositories/StepRepositoryImpl.swift
import SwiftData
import Foundation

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
}
