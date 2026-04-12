// AuraWalk/Data/Repositories/StepRepositoryProtocol.swift
import Foundation

protocol StepRepositoryProtocol {
    func fetchSteps(for date: Date) async throws -> Int
    func saveRecord(_ record: DailyStepRecord) async throws
    func fetchRecords(from: Date, to: Date) async throws -> [DailyStepRecord]
}

extension StepRepositoryProtocol {
    func fetchTodaySteps() async throws -> Int {
        try await fetchSteps(for: .now)
    }
}
