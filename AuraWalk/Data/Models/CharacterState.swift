// AuraWalk/Data/Models/CharacterState.swift
import SwiftData
import Foundation

@Model
final class CharacterState {
    @Attribute(.unique) var id: UUID
    var name: String
    var level: Int
    var currentEXP: Int
    var totalEXP: Int
    var streakDays: Int
    var lastActiveDate: Date
    var evolutionStage: Int  // 0~4 (5단계 진화)
    var characterType: String  // "default" (MVP: 단일 계열)
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String = "Aurora",
        level: Int = 1,
        currentEXP: Int = 0,
        totalEXP: Int = 0,
        streakDays: Int = 0,
        lastActiveDate: Date = .now,
        evolutionStage: Int = 0,
        characterType: String = "default",
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.level = level
        self.currentEXP = currentEXP
        self.totalEXP = totalEXP
        self.streakDays = streakDays
        self.lastActiveDate = lastActiveDate
        self.evolutionStage = evolutionStage
        self.characterType = characterType
        self.createdAt = createdAt
    }
}
