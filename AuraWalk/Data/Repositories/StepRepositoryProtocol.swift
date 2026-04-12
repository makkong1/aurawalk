import Foundation

protocol StepRepositoryProtocol {
    func fetchTodaySteps() async throws -> Int
    func fetchSteps(for date: Date) async throws -> Int
    func saveRecord(_ record: DailyStepRecord) async throws
    func fetchRecords(from: Date, to: Date) async throws -> [DailyStepRecord]
}
