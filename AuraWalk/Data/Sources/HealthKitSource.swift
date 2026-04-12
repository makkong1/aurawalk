import HealthKit
import Foundation

final class HealthKitSource {
    private let store = HKHealthStore()
    private let stepType = HKQuantityType(.stepCount)

    // MARK: - Authorization

    func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw HealthKitError.notAvailable
        }
        try await store.requestAuthorization(toShare: [], read: [stepType])
    }

    var isAuthorized: Bool {
        store.authorizationStatus(for: stepType) == .sharingAuthorized
    }

    // MARK: - Step Queries

    func fetchSteps(for date: Date) async throws -> Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start)!
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, statistics, error in
                if let error { continuation.resume(throwing: error); return }
                let steps = statistics?.sumQuantity()?.doubleValue(for: .count()) ?? 0
                continuation.resume(returning: Int(steps))
            }
            store.execute(query)
        }
    }

    // MARK: - Background Delivery

    func enableBackgroundDelivery(handler: @escaping () -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else { return }

        let query = HKObserverQuery(sampleType: stepType, predicate: nil) { _, completionHandler, error in
            if error == nil { handler() }
            completionHandler()
        }
        store.execute(query)

        store.enableBackgroundDelivery(for: stepType, frequency: .hourly) { _, _ in }
    }
}

enum HealthKitError: Error {
    case notAvailable
    case unauthorized
}
