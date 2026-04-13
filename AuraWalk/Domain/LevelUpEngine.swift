// AuraWalk/Domain/LevelUpEngine.swift
import Foundation

struct LevelUpResult {
    let newLevel: Int
    let newEvolutionStage: Int
    let remainingEXP: Int
    let didEvolve: Bool
}

final class LevelUpEngine {
    private let expEngine: EXPEngine

    init(expEngine: EXPEngine) {
        self.expEngine = expEngine
    }

    /// 레벨업 처리. 레벨업 없으면 nil 반환.
    func process(character: CharacterState) -> LevelUpResult? {
        let required = expEngine.requiredEXP(for: character.level)
        guard character.currentEXP >= required else { return nil }

        let newLevel = character.level + 1
        let remaining = character.currentEXP - required
        let oldStage = expEngine.evolutionStage(for: character.level)
        let newStage = expEngine.evolutionStage(for: newLevel)
        let didEvolve = newStage > oldStage

        return LevelUpResult(
            newLevel: newLevel,
            newEvolutionStage: newStage,
            remainingEXP: remaining,
            didEvolve: didEvolve
        )
    }

    /// CharacterState에 레벨업 결과 반영
    func apply(result: LevelUpResult, to character: CharacterState) {
        character.level = result.newLevel
        character.evolutionStage = result.newEvolutionStage
        character.currentEXP = result.remainingEXP
    }
}
