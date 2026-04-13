// AuraWalk/Data/Repositories/StepRepositoryProtocol.swift
import Foundation

@MainActor
protocol StepRepositoryProtocol {
    func fetchSteps(for date: Date) async throws -> Int
    func saveRecord(_ record: DailyStepRecord) async throws
    func fetchRecords(from: Date, to: Date) async throws -> [DailyStepRecord]
    /// 오늘 날짜 기준으로 존재하면 업데이트, 없으면 삽입
    func upsertTodayRecord(steps: Int, earnedEXP: Int, milestoneBonus: Int, streakMultiplier: Double) async throws
}

extension StepRepositoryProtocol {
    func fetchTodaySteps() async throws -> Int {
        try await fetchSteps(for: .now)
    }
}
