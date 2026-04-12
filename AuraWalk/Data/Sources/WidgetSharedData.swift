// AuraWalk/Data/Sources/WidgetSharedData.swift
import Foundation

struct WidgetSharedData: Codable {
    var todaySteps: Int
    var currentLevel: Int
    var currentEXP: Int
    var requiredEXP: Int
    var characterName: String
    var evolutionStage: Int

    static let appGroupID = "group.com.aurawk.shared"
    static let userDefaultsKey = "widgetSharedData"

    private static func defaults() -> UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    static func load() -> WidgetSharedData {
        let defaults = defaults()
        guard let data = defaults.data(forKey: userDefaultsKey),
              let decoded = try? JSONDecoder().decode(WidgetSharedData.self, from: data) else {
            return WidgetSharedData(
                todaySteps: 0, currentLevel: 1, currentEXP: 0,
                requiredEXP: 1500, characterName: "Aurora", evolutionStage: 0
            )
        }
        return decoded
    }

    func save() {
        let defaults = Self.defaults()
        if let encoded = try? JSONEncoder().encode(self) {
            defaults.set(encoded, forKey: Self.userDefaultsKey)
        }
    }
}
