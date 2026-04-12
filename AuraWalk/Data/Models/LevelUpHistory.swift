// AuraWalk/Data/Models/LevelUpHistory.swift
import SwiftData
import Foundation

@Model
final class LevelUpHistory {
    @Attribute(.unique) var id: UUID
    var fromLevel: Int
    var toLevel: Int
    var evolutionStage: Int
    var occurredAt: Date
    var totalStepsAtEvent: Int

    init(
        id: UUID = UUID(),
        fromLevel: Int,
        toLevel: Int,
        evolutionStage: Int,
        occurredAt: Date = .now,
        totalStepsAtEvent: Int
    ) {
        self.id = id
        self.fromLevel = fromLevel
        self.toLevel = toLevel
        self.evolutionStage = evolutionStage
        self.occurredAt = occurredAt
        self.totalStepsAtEvent = totalStepsAtEvent
    }
}
