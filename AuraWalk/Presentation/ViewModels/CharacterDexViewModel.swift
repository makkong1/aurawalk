// AuraWalk/Presentation/ViewModels/CharacterDexViewModel.swift
import Observation

@MainActor
@Observable
final class CharacterDexViewModel {
    var character: CharacterState?
    var levelUpHistory: [LevelUpHistory] = []
    private let characterRepo: CharacterRepositoryProtocol
    private let expEngine = EXPEngine()

    init(characterRepo: CharacterRepositoryProtocol) {
        self.characterRepo = characterRepo
    }

    func onAppear() async {
        character = try? await characterRepo.fetchCharacter()
        levelUpHistory = (try? await characterRepo.fetchLevelUpHistory()) ?? []
    }

    var unlockedStages: [Int] {
        guard let character else { return [0] }
        return Array(0...character.evolutionStage)
    }

    func lottieFile(for stage: Int) -> String {
        let files = ["character_idle", "character_walk", "character_levelup", "character_evolve", "character_sleep"]
        return files[min(stage, files.count - 1)]
    }
}
