// AuraWalk/Data/Repositories/CharacterRepositoryImpl.swift
import SwiftData
import Foundation

@MainActor
final class CharacterRepositoryImpl: CharacterRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchCharacter() async throws -> CharacterState {
        let descriptor = FetchDescriptor<CharacterState>(
            sortBy: [SortDescriptor(\.createdAt)]
        )
        let results = try context.fetch(descriptor)
        if let existing = results.first { return existing }

        // 최초 실행: 기본 캐릭터 생성
        let newCharacter = CharacterState()
        context.insert(newCharacter)
        try context.save()
        return newCharacter
    }

    func update(_ state: CharacterState) async throws {
        try context.save()
    }

    func fetchLevelUpHistory() async throws -> [LevelUpHistory] {
        let descriptor = FetchDescriptor<LevelUpHistory>(
            sortBy: [SortDescriptor(\.occurredAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func saveLevelUpHistory(_ history: LevelUpHistory) async throws {
        context.insert(history)
        try context.save()
    }
}
