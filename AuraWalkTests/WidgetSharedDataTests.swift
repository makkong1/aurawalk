// AuraWalkTests/WidgetSharedDataTests.swift
import Testing
@testable import AuraWalk

struct WidgetSharedDataTests {

    @Test func defaultLoadReturnsValidData() {
        // WidgetSharedData.load()는 항상 유효한 기본값 반환 (크래시 없음)
        let data = WidgetSharedData.load()
        #expect(data.currentLevel >= 1)
        #expect(data.requiredEXP > 0)
        #expect(!data.characterName.isEmpty)
        #expect(data.evolutionStage >= 0)
    }

    @Test func encodingRoundtrip() throws {
        // Codable 인코딩/디코딩 일관성
        let original = WidgetSharedData(
            todaySteps: 8500,
            currentLevel: 12,
            currentEXP: 15000,
            requiredEXP: 22000,
            characterName: "Aurora",
            evolutionStage: 1
        )
        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(WidgetSharedData.self, from: encoded)

        #expect(decoded.todaySteps == original.todaySteps)
        #expect(decoded.currentLevel == original.currentLevel)
        #expect(decoded.currentEXP == original.currentEXP)
        #expect(decoded.requiredEXP == original.requiredEXP)
        #expect(decoded.characterName == original.characterName)
        #expect(decoded.evolutionStage == original.evolutionStage)
    }
}
