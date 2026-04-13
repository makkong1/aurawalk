// AuraWalk/Domain/EXPEngine.swift
import Foundation

final class EXPEngine {

    // MARK: - EXP 계산

    func calculateEXP(steps: Int, streak: Int) -> Int {
        let base = steps
        let bonus = milestoneBonus(for: steps)
        let multiplier = streakMultiplier(for: streak)
        return Int(Double(base + bonus) * multiplier)
    }

    // MARK: - 레벨 요구 EXP

    func requiredEXP(for level: Int) -> Int {
        let level = Double(level)
        return Int(1000 * pow(level, 1.6) + 500 * level)
    }

    // MARK: - 레벨업 체크 (nil이면 레벨업 없음, Int면 새 레벨)

    func checkLevelUp(currentEXP: Int, currentLevel: Int) -> Int? {
        let required = requiredEXP(for: currentLevel)
        guard currentEXP >= required else { return nil }
        return currentLevel + 1
    }

    // MARK: - 진화 스테이지 (레벨 기반)

    func evolutionStage(for level: Int) -> Int {
        switch level {
        case 1...9: return 0
        case 10...19: return 1
        case 20...29: return 2
        case 30...39: return 3
        default: return 4
        }
    }

    // MARK: - Private

    private func milestoneBonus(for steps: Int) -> Int {
        switch steps {
        case 10000...: return 2000
        case 8000...: return 1000
        case 5000...: return 500
        default: return 0
        }
    }

    private func streakMultiplier(for streakDays: Int) -> Double {
        min(1.0 + Double(streakDays) * 0.05, 1.5)
    }
}
