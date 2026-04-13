// AuraWalkTests/LevelUpEngineEdgeCaseTests.swift
import Testing
@testable import AuraWalk

struct LevelUpEngineEdgeCaseTests {
    let expEngine = EXPEngine()

    // MARK: - 경계값

    @Test func exactlyAtRequiredEXP() {
        // 정확히 requiredEXP: 레벨업 발생, remainingEXP = 0
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.level = 1
        character.currentEXP = expEngine.requiredEXP(for: 1)  // 1500
        let result = engine.process(character: character)
        #expect(result?.newLevel == 2)
        #expect(result?.remainingEXP == 0)
    }

    @Test func oneEXPBelowRequired() {
        // requiredEXP - 1: 레벨업 안 함
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.level = 1
        character.currentEXP = expEngine.requiredEXP(for: 1) - 1  // 1499
        let result = engine.process(character: character)
        #expect(result == nil)
    }

    // MARK: - 진화 경계값 (레벨 10, 20, 30, 40)

    @Test func evolutionAtLevel20() {
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.level = 19
        character.currentEXP = expEngine.requiredEXP(for: 19)
        let result = engine.process(character: character)
        #expect(result?.newLevel == 20)
        #expect(result?.didEvolve == true)
        #expect(result?.newEvolutionStage == 2)
    }

    @Test func evolutionAtLevel30() {
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.level = 29
        character.currentEXP = expEngine.requiredEXP(for: 29)
        let result = engine.process(character: character)
        #expect(result?.newLevel == 30)
        #expect(result?.didEvolve == true)
        #expect(result?.newEvolutionStage == 3)
    }

    @Test func noEvolutionWithinSameStage() {
        // Lv.5 → Lv.6: 진화 없음 (둘 다 stage 0)
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.level = 5
        character.currentEXP = expEngine.requiredEXP(for: 5)
        let result = engine.process(character: character)
        #expect(result?.didEvolve == false)
    }

    // MARK: - apply 함수 검증

    @Test func applyMutatesCharacterCorrectly() {
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.level = 1
        character.currentEXP = 2000

        guard let result = engine.process(character: character) else {
            Issue.record("레벨업 결과가 nil — 테스트 전제 오류")
            return
        }
        engine.apply(result: result, to: character)

        #expect(character.level == 2)
        #expect(character.currentEXP == 500)      // 2000 - 1500
        #expect(character.evolutionStage == 0)    // Lv.2는 stage 0
    }

    @Test func applyEvolutionStageMutatesCorrectly() {
        let engine = LevelUpEngine(expEngine: expEngine)
        let character = CharacterState()
        character.level = 9
        character.evolutionStage = 0
        character.currentEXP = expEngine.requiredEXP(for: 9)

        guard let result = engine.process(character: character) else {
            Issue.record("레벨업 결과가 nil — 테스트 전제 오류")
            return
        }
        engine.apply(result: result, to: character)

        #expect(character.level == 10)
        #expect(character.evolutionStage == 1)
    }
}
