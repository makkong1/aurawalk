// AuraWalkTests/EXPEngineEdgeCaseTests.swift
import Testing
@testable import AuraWalk

struct EXPEngineEdgeCaseTests {

    let engine = EXPEngine()

    // MARK: - 경계값 테스트

    @Test func zeroSteps() {
        // 0걸음 → 0 EXP
        #expect(engine.calculateEXP(steps: 0, streak: 0) == 0)
    }

    @Test func zeroStepsWithStreak() {
        // 걸음 0이면 스트릭 배수 적용해도 0
        #expect(engine.calculateEXP(steps: 0, streak: 7) == 0)
    }

    @Test func milestoneExactBoundary4999() {
        // 4999보: 마일스톤 없음
        #expect(engine.calculateEXP(steps: 4999, streak: 0) == 4999)
    }

    @Test func milestoneExactBoundary7999() {
        // 7999보: 5000 구간 보너스 +500
        #expect(engine.calculateEXP(steps: 7999, streak: 0) == 8499)
    }

    @Test func milestoneExactBoundary9999() {
        // 9999보: 8000 구간 보너스 +1000
        #expect(engine.calculateEXP(steps: 9999, streak: 0) == 10999)
    }

    @Test func veryHighStepCount() {
        // 50000보: 10000+ 보너스 +2000, streak 없음
        #expect(engine.calculateEXP(steps: 50000, streak: 0) == 52000)
    }

    // MARK: - 스트릭 경계값

    @Test func streakZero() {
        // streak=0: multiplier 1.0
        let exp = engine.calculateEXP(steps: 1000, streak: 0)
        #expect(exp == 1000)
    }

    @Test func streakExactCap() {
        // streak=10: min(1.0 + 10*0.05, 1.5) = 1.5, 딱 캡에 도달
        let exp = engine.calculateEXP(steps: 1000, streak: 10)
        #expect(exp == 1500)
    }

    @Test func streakOverCap() {
        // streak=100: 캡(1.5) 초과 안 됨 → streak=10과 동일 결과
        let exp10 = engine.calculateEXP(steps: 1000, streak: 10)
        let exp100 = engine.calculateEXP(steps: 1000, streak: 100)
        #expect(exp10 == exp100)
    }

    // MARK: - requiredEXP 단조 증가 검증

    @Test func requiredEXPMonotonicallyIncreasing() {
        // 레벨이 올라갈수록 요구 EXP가 반드시 증가해야 함
        for level in 1..<50 {
            #expect(engine.requiredEXP(for: level) < engine.requiredEXP(for: level + 1))
        }
    }

    @Test func requiredEXPLevel50IsReasonable() {
        // 50레벨 요구 EXP가 적절한 범위 (100만 ~ 5000만)
        let req = engine.requiredEXP(for: 50)
        #expect(req > 1_000_000)
        #expect(req < 50_000_000)
    }

    // MARK: - evolutionStage 경계값

    @Test func evolutionStageBoundaries() {
        let engine = EXPEngine()
        #expect(engine.evolutionStage(for: 1) == 0)
        #expect(engine.evolutionStage(for: 9) == 0)
        #expect(engine.evolutionStage(for: 10) == 1)
        #expect(engine.evolutionStage(for: 19) == 1)
        #expect(engine.evolutionStage(for: 20) == 2)
        #expect(engine.evolutionStage(for: 29) == 2)
        #expect(engine.evolutionStage(for: 30) == 3)
        #expect(engine.evolutionStage(for: 39) == 3)
        #expect(engine.evolutionStage(for: 40) == 4)
        #expect(engine.evolutionStage(for: 50) == 4)
    }
}
