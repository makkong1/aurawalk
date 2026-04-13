// AuraWalkTests/LevelUpEngineTests.swift
import Testing
@testable import AuraWalk

struct LevelUpEngineTests {
    let expEngine = EXPEngine()

    @Test func noLevelUpWhenEXPInsufficient() {
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.currentEXP = 100
        character.level = 1
        let result = engine.process(character: character)
        #expect(result == nil)
    }

    @Test func levelUpWhenEXPSufficient() {
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.currentEXP = 1500  // lv1 requiredEXP
        character.level = 1
        let result = engine.process(character: character)
        #expect(result?.newLevel == 2)
        #expect(result?.didEvolve == false)
    }

    @Test func evolutionAtLevel10() {
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.level = 9
        character.currentEXP = expEngine.requiredEXP(for: 9)
        let result = engine.process(character: character)
        #expect(result?.newLevel == 10)
        #expect(result?.didEvolve == true)
        #expect(result?.newEvolutionStage == 1)
    }

    @Test func remainingEXPCarriedOver() {
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.level = 1
        character.currentEXP = 2000  // 1500 required, 500 leftover
        let result = engine.process(character: character)
        #expect(result?.remainingEXP == 500)
    }
}
