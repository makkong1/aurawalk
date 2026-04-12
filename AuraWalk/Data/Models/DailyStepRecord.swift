// AuraWalk/Data/Models/DailyStepRecord.swift
import SwiftData
import Foundation

@Model
final class DailyStepRecord {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var date: Date
    var steps: Int
    var earnedEXP: Int
    var milestoneBonus: Int
    var streakMultiplier: Double

    init(
        id: UUID = UUID(),
        date: Date,
        steps: Int,
        earnedEXP: Int,
        milestoneBonus: Int = 0,
        streakMultiplier: Double = 1.0
    ) {
        self.id = id
        self.date = date
        self.steps = steps
        self.earnedEXP = earnedEXP
        self.milestoneBonus = milestoneBonus
        self.streakMultiplier = streakMultiplier
    }
}
