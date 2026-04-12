import SwiftUI
import SwiftData

@main
struct AuraWalkApp: App {
    var body: some Scene {
        WindowGroup {
            ContentRootView()
                .modelContainer(for: [CharacterState.self, DailyStepRecord.self, LevelUpHistory.self])
        }
    }
}
