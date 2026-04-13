// AuraWalkTests/EXPEngineTests.swift
import Testing
@testable import AuraWalk

struct EXPEngineTests {

    @Test func basicStepConversion() {
        let engine = EXPEngine()
        // 1걸음 = 1 EXP, 스트릭 없음, 마일스톤 미달
        let exp = engine.calculateEXP(steps: 1000, streak: 0)
        #expect(exp == 1000)
    }

    @Test func milestoneBonus5000() {
        let engine = EXPEngine()
        // 5000~7999보: +500 보너스
        let exp = engine.calculateEXP(steps: 5000, streak: 0)
        #expect(exp == 5500)
    }

    @Test func milestoneBonus8000() {
        let engine = EXPEngine()
        let exp = engine.calculateEXP(steps: 8000, streak: 0)
        #expect(exp == 9000)  // 8000 + 1000
    }

    @Test func milestoneBonus10000() {
        let engine = EXPEngine()
        let exp = engine.calculateEXP(steps: 10000, streak: 0)
        #expect(exp == 12000)  // 10000 + 2000
    }

    @Test func streakMultiplierCap() {
        let engine = EXPEngine()
        // streakDays=10: min(1.0 + 10*0.05, 1.5) = 1.5
        let exp = engine.calculateEXP(steps: 10000, streak: 10)
        #expect(exp == 18000)  // (10000 + 2000) * 1.5
    }

    @Test func streakMultiplierPartial() {
        let engine = EXPEngine()
        // streakDays=2: 1.0 + 2*0.05 = 1.1
        let exp = engine.calculateEXP(steps: 5000, streak: 2)
        #expect(exp == 6050)  // (5000 + 500) * 1.1
    }

    @Test func requiredEXPLevel1() {
        let engine = EXPEngine()
        #expect(engine.requiredEXP(for: 1) == 1500)
    }

    @Test func requiredEXPLevel5() {
        let engine = EXPEngine()
        // 1000 * (5^1.6) + 500 * 5 = 1000 * 10.556 + 2500 ≈ 13056 → rounded to nearest int
        let required = engine.requiredEXP(for: 5)
        #expect(required > 10000)
        #expect(required < 15000)
    }
}
