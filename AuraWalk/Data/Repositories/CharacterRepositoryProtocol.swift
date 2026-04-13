import Foundation

@MainActor
protocol CharacterRepositoryProtocol {
    func fetchCharacter() async throws -> CharacterState
    func update(_ state: CharacterState) async throws
    func fetchLevelUpHistory() async throws -> [LevelUpHistory]
    func saveLevelUpHistory(_ history: LevelUpHistory) async throws
}
