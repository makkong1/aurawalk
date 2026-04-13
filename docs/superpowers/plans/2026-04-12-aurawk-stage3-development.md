# AuraWalk Stage 3 Development Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** AuraWalk iOS 앱의 전체 코드베이스를 Data → Domain → Presentation → Widget → Integration 순서로 구현한다.

**Architecture:** MVVM + Domain Layer. Presentation은 ViewModel(@Observable)에만 의존하고, ViewModel은 Domain Engine Protocol을 통해 비즈니스 로직을 호출하며, Repository Protocol이 Data Source를 추상화한다. 모든 레이어는 단방향으로만 의존한다.

**Tech Stack:** Swift 6.0, SwiftUI, SwiftData, HealthKit, WidgetKit, Lottie (lottie-ios 5.x), StoreKit 2, ImageRenderer, UNUserNotificationCenter

---

## File Map

### Main Target: AuraWalk
```
AuraWalk/
├── App/
│   ├── AuraWalkApp.swift
│   └── AppDelegate.swift
├── Data/
│   ├── Models/
│   │   ├── CharacterState.swift
│   │   ├── DailyStepRecord.swift
│   │   └── LevelUpHistory.swift
│   ├── Repositories/
│   │   ├── CharacterRepositoryProtocol.swift
│   │   ├── StepRepositoryProtocol.swift
│   │   ├── CharacterRepositoryImpl.swift
│   │   └── StepRepositoryImpl.swift
│   └── Sources/
│       ├── HealthKitSource.swift
│       └── WidgetSharedData.swift
├── Domain/
│   ├── EXPEngine.swift
│   ├── LevelUpEngine.swift
│   ├── ShareCardEngine.swift
│   ├── NotificationEngine.swift
│   └── Resources/LevelTable.json
├── Presentation/
│   ├── ViewModels/
│   │   ├── HomeViewModel.swift
│   │   ├── StatsViewModel.swift
│   │   ├── CharacterDexViewModel.swift
│   │   └── SettingsViewModel.swift
│   └── Views/
│       ├── Onboarding/
│       │   ├── SplashView.swift
│       │   ├── OnboardingConceptView.swift
│       │   ├── OnboardingCharacterPickView.swift
│       │   └── OnboardingHealthKitView.swift
│       ├── Home/
│       │   └── HomeView.swift
│       ├── Stats/
│       │   └── StatsView.swift
│       ├── CharacterDex/
│       │   └── CharacterDexView.swift
│       ├── LevelUp/
│       │   └── LevelUpView.swift
│       ├── ShareCard/
│       │   └── ShareCardView.swift
│       └── Settings/
│           └── SettingsView.swift
└── Resources/
    ├── Lotties/         ← LottieFiles 무료 에셋 5종
    └── Assets.xcassets

AuraWalkWidget/
├── AuraWalkWidget.swift
├── WidgetEntry.swift
└── WidgetViews.swift

AuraWalkTests/
├── EXPEngineTests.swift
├── LevelUpEngineTests.swift
└── RepositoryTests.swift
```

---

## Task 0: 프로젝트 스캐폴딩

**Files:**
- Create: `AuraWalk.xcodeproj` (Xcode GUI)
- Create: `Domain/Resources/LevelTable.json`
- Create: `App/AuraWalkApp.swift`

- [ ] **Step 1: Xcode 프로젝트 생성**

  Xcode → New Project → iOS App
  - Product Name: `AuraWalk`
  - Bundle ID: `com.aurawk.app`
  - Interface: SwiftUI
  - Minimum Deployments: iOS 17.2

- [ ] **Step 2: Widget Extension 타겟 추가**

  File → New → Target → Widget Extension
  - Product Name: `AuraWalkWidget`
  - Include Configuration App Intent: OFF

- [ ] **Step 3: App Group 설정**

  두 타겟 모두 Signing & Capabilities → + → App Groups
  - App Group ID: `group.com.aurawk.shared`

- [ ] **Step 4: lottie-ios 패키지 추가**

  File → Add Package Dependencies
  - URL: `https://github.com/airbnb/lottie-ios`
  - Version: 5.x (Up to Next Major)
  - Add to: AuraWalk target only

- [ ] **Step 5: LottieFiles에서 무료 에셋 5종 다운로드**

  https://lottiefiles.com/free-animations 에서 캐릭터 느낌의 애니메이션 5종 다운로드 후
  `AuraWalk/Resources/Lotties/` 폴더에 추가:
  - `character_idle.json`
  - `character_walk.json`
  - `character_levelup.json`
  - `character_evolve.json`
  - `character_sleep.json`

- [ ] **Step 6: LevelTable.json 생성**

  `AuraWalk/Domain/Resources/LevelTable.json`:
  ```json
  {
    "levels": [
      { "level": 1, "requiredEXP": 1500 },
      { "level": 2, "requiredEXP": 3412 },
      { "level": 3, "requiredEXP": 5732 },
      { "level": 4, "requiredEXP": 8404 },
      { "level": 5, "requiredEXP": 11392 },
      { "level": 6, "requiredEXP": 14670 },
      { "level": 7, "requiredEXP": 18214 },
      { "level": 8, "requiredEXP": 22008 },
      { "level": 9, "requiredEXP": 26040 },
      { "level": 10, "requiredEXP": 30300 },
      { "level": 11, "requiredEXP": 34777 },
      { "level": 12, "requiredEXP": 39461 },
      { "level": 13, "requiredEXP": 44344 },
      { "level": 14, "requiredEXP": 49421 },
      { "level": 15, "requiredEXP": 54683 },
      { "level": 20, "requiredEXP": 82900 },
      { "level": 30, "requiredEXP": 163500 },
      { "level": 40, "requiredEXP": 270800 },
      { "level": 50, "requiredEXP": 403000 }
    ]
  }
  ```

- [ ] **Step 7: AuraWalkApp.swift 작성**

  ```swift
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
  ```

- [ ] **Step 8: tasks.json 초기화**

  프로젝트 루트 `tasks.json` 업데이트:
  ```json
  {
    "stage": 3,
    "status": "in_progress",
    "date": "2026-04-12",
    "current_layer": "data",
    "completed_tasks": [],
    "next_task": "Task 1: SwiftData Models"
  }
  ```

- [ ] **Step 9: 커밋**
  ```bash
  git init
  git add .
  git commit -m "chore: scaffold AuraWalk Xcode project with Widget target and App Group"
  ```

---

## Task 1: SwiftData 모델 구현

**Files:**
- Create: `AuraWalk/Data/Models/CharacterState.swift`
- Create: `AuraWalk/Data/Models/DailyStepRecord.swift`
- Create: `AuraWalk/Data/Models/LevelUpHistory.swift`

- [ ] **Step 1: CharacterState 모델 작성**

  ```swift
  // AuraWalk/Data/Models/CharacterState.swift
  import SwiftData
  import Foundation

  @Model
  final class CharacterState {
      var id: UUID
      var name: String
      var level: Int
      var currentEXP: Int
      var totalEXP: Int
      var streakDays: Int
      var lastActiveDate: Date
      var evolutionStage: Int  // 0~4 (5단계 진화)
      var characterType: String  // "default" (MVP: 단일 계열)
      var createdAt: Date

      init(
          id: UUID = UUID(),
          name: String = "Aurora",
          level: Int = 1,
          currentEXP: Int = 0,
          totalEXP: Int = 0,
          streakDays: Int = 0,
          lastActiveDate: Date = .now,
          evolutionStage: Int = 0,
          characterType: String = "default",
          createdAt: Date = .now
      ) {
          self.id = id
          self.name = name
          self.level = level
          self.currentEXP = currentEXP
          self.totalEXP = totalEXP
          self.streakDays = streakDays
          self.lastActiveDate = lastActiveDate
          self.evolutionStage = evolutionStage
          self.characterType = characterType
          self.createdAt = createdAt
      }
  }
  ```

- [ ] **Step 2: DailyStepRecord 모델 작성**

  ```swift
  // AuraWalk/Data/Models/DailyStepRecord.swift
  import SwiftData
  import Foundation

  @Model
  final class DailyStepRecord {
      var id: UUID
      var date: Date
      var steps: Int
      var earnedEXP: Int
      var milestoneBonus: Int
      var streakMultiplier: Double

      init(
          id: UUID = UUID(),
          date: Date,
          steps: Int,
          earnedEXP: Int,
          milestoneBonus: Int = 0,
          streakMultiplier: Double = 1.0
      ) {
          self.id = id
          self.date = date
          self.steps = steps
          self.earnedEXP = earnedEXP
          self.milestoneBonus = milestoneBonus
          self.streakMultiplier = streakMultiplier
      }
  }
  ```

- [ ] **Step 3: LevelUpHistory 모델 작성**

  ```swift
  // AuraWalk/Data/Models/LevelUpHistory.swift
  import SwiftData
  import Foundation

  @Model
  final class LevelUpHistory {
      var id: UUID
      var fromLevel: Int
      var toLevel: Int
      var evolutionStage: Int
      var occurredAt: Date
      var totalStepsAtEvent: Int

      init(
          id: UUID = UUID(),
          fromLevel: Int,
          toLevel: Int,
          evolutionStage: Int,
          occurredAt: Date = .now,
          totalStepsAtEvent: Int
      ) {
          self.id = id
          self.fromLevel = fromLevel
          self.toLevel = toLevel
          self.evolutionStage = evolutionStage
          self.occurredAt = occurredAt
          self.totalStepsAtEvent = totalStepsAtEvent
      }
  }
  ```

- [ ] **Step 4: 빌드 확인**

  Xcode에서 `⌘B` — 에러 없이 빌드 성공 확인

- [ ] **Step 5: 커밋**
  ```bash
  git add AuraWalk/Data/Models/
  git commit -m "feat: add SwiftData models (CharacterState, DailyStepRecord, LevelUpHistory)"
  ```

---

## Task 2: Repository 프로토콜 & WidgetSharedData

**Files:**
- Create: `AuraWalk/Data/Repositories/CharacterRepositoryProtocol.swift`
- Create: `AuraWalk/Data/Repositories/StepRepositoryProtocol.swift`
- Create: `AuraWalk/Data/Sources/WidgetSharedData.swift`

- [ ] **Step 1: CharacterRepositoryProtocol 작성**

  ```swift
  // AuraWalk/Data/Repositories/CharacterRepositoryProtocol.swift
  import Foundation

  protocol CharacterRepositoryProtocol {
      func fetchCharacter() async throws -> CharacterState
      func update(_ state: CharacterState) async throws
      func fetchLevelUpHistory() async throws -> [LevelUpHistory]
      func saveLevelUpHistory(_ history: LevelUpHistory) async throws
  }
  ```

- [ ] **Step 2: StepRepositoryProtocol 작성**

  ```swift
  // AuraWalk/Data/Repositories/StepRepositoryProtocol.swift
  import Foundation

  protocol StepRepositoryProtocol {
      func fetchTodaySteps() async throws -> Int
      func fetchSteps(for date: Date) async throws -> Int
      func saveRecord(_ record: DailyStepRecord) async throws
      func fetchRecords(from: Date, to: Date) async throws -> [DailyStepRecord]
  }
  ```

- [ ] **Step 3: WidgetSharedData 작성**

  ```swift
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

      static func load() -> WidgetSharedData {
          let defaults = UserDefaults(suiteName: appGroupID)!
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
          let defaults = UserDefaults(suiteName: Self.appGroupID)!
          if let encoded = try? JSONEncoder().encode(self) {
              defaults.set(encoded, forKey: Self.userDefaultsKey)
          }
      }
  }
  ```

- [ ] **Step 4: 커밋**
  ```bash
  git add AuraWalk/Data/Repositories/ AuraWalk/Data/Sources/WidgetSharedData.swift
  git commit -m "feat: add Repository protocols and WidgetSharedData App Group bridge"
  ```

---

## Task 3: HealthKitSource 구현

**Files:**
- Create: `AuraWalk/Data/Sources/HealthKitSource.swift`

- [ ] **Step 1: HealthKitSource 작성**

  ```swift
  // AuraWalk/Data/Sources/HealthKitSource.swift
  import HealthKit
  import Foundation

  final class HealthKitSource {
      private let store = HKHealthStore()
      private let stepType = HKQuantityType(.stepCount)

      // MARK: - Authorization

      func requestAuthorization() async throws {
          guard HKHealthStore.isHealthDataAvailable() else {
              throw HealthKitError.notAvailable
          }
          try await store.requestAuthorization(toShare: [], read: [stepType])
      }

      var isAuthorized: Bool {
          store.authorizationStatus(for: stepType) == .sharingAuthorized
      }

      // MARK: - Step Queries

      func fetchSteps(for date: Date) async throws -> Int {
          let calendar = Calendar.current
          let start = calendar.startOfDay(for: date)
          let end = calendar.date(byAdding: .day, value: 1, to: start)!
          let predicate = HKQuery.predicateForSamples(withStart: start, end: end)

          return try await withCheckedThrowingContinuation { continuation in
              let query = HKStatisticsQuery(
                  quantityType: stepType,
                  quantitySamplePredicate: predicate,
                  options: .cumulativeSum
              ) { _, statistics, error in
                  if let error { continuation.resume(throwing: error); return }
                  let steps = statistics?.sumQuantity()?.doubleValue(for: .count()) ?? 0
                  continuation.resume(returning: Int(steps))
              }
              store.execute(query)
          }
      }

      // MARK: - Background Delivery

      func enableBackgroundDelivery(handler: @escaping () -> Void) throws {
          guard HKHealthStore.isHealthDataAvailable() else { return }

          let query = HKObserverQuery(sampleType: stepType, predicate: nil) { _, completionHandler, error in
              if error == nil { handler() }
              completionHandler()
          }
          store.execute(query)

          store.enableBackgroundDelivery(for: stepType, frequency: .hourly) { _, _ in }
      }
  }

  enum HealthKitError: Error {
      case notAvailable
      case unauthorized
  }
  ```

- [ ] **Step 2: Info.plist에 HealthKit 권한 키 추가**

  `AuraWalk/Info.plist`에 추가:
  ```xml
  <key>NSHealthShareUsageDescription</key>
  <string>걸음 수를 읽어 캐릭터를 성장시킵니다.</string>
  ```

  Xcode: Target → Signing & Capabilities → + → HealthKit 체크

- [ ] **Step 3: 커밋**
  ```bash
  git add AuraWalk/Data/Sources/HealthKitSource.swift AuraWalk/Info.plist
  git commit -m "feat: add HealthKitSource with step queries and background delivery"
  ```

---

## Task 4: Repository 구현체

**Files:**
- Create: `AuraWalk/Data/Repositories/CharacterRepositoryImpl.swift`
- Create: `AuraWalk/Data/Repositories/StepRepositoryImpl.swift`

- [ ] **Step 1: CharacterRepositoryImpl 작성**

  ```swift
  // AuraWalk/Data/Repositories/CharacterRepositoryImpl.swift
  import SwiftData
  import Foundation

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
  ```

- [ ] **Step 2: StepRepositoryImpl 작성**

  ```swift
  // AuraWalk/Data/Repositories/StepRepositoryImpl.swift
  import SwiftData
  import Foundation

  final class StepRepositoryImpl: StepRepositoryProtocol {
      private let context: ModelContext
      private let healthKitSource: HealthKitSource

      init(context: ModelContext, healthKitSource: HealthKitSource) {
          self.context = context
          self.healthKitSource = healthKitSource
      }

      func fetchTodaySteps() async throws -> Int {
          try await healthKitSource.fetchSteps(for: .now)
      }

      func fetchSteps(for date: Date) async throws -> Int {
          try await healthKitSource.fetchSteps(for: date)
      }

      func saveRecord(_ record: DailyStepRecord) async throws {
          context.insert(record)
          try context.save()
      }

      func fetchRecords(from: Date, to: Date) async throws -> [DailyStepRecord] {
          let predicate = #Predicate<DailyStepRecord> { record in
              record.date >= from && record.date <= to
          }
          let descriptor = FetchDescriptor<DailyStepRecord>(
              predicate: predicate,
              sortBy: [SortDescriptor(\.date, order: .reverse)]
          )
          return try context.fetch(descriptor)
      }
  }
  ```

- [ ] **Step 3: 빌드 확인**

  `⌘B` — 에러 없이 빌드 성공

- [ ] **Step 4: 커밋**
  ```bash
  git add AuraWalk/Data/Repositories/
  git commit -m "feat: implement CharacterRepositoryImpl and StepRepositoryImpl"
  ```

---

## Task 5: EXPEngine 구현 (TDD)

**Files:**
- Create: `AuraWalk/Domain/EXPEngine.swift`
- Create: `AuraWalkTests/EXPEngineTests.swift`

- [ ] **Step 1: 실패하는 테스트 먼저 작성**

  ```swift
  // AuraWalkTests/EXPEngineTests.swift
  import Testing
  @testable import AuraWalk

  struct EXPEngineTests {

      @Test func basicStepConversion() {
          let engine = EXPEngine()
          // 1걸음 = 1 EXP, 스트릭 없음
          let exp = engine.calculateEXP(steps: 5000, streak: 0)
          #expect(exp == 5000)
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
  ```

- [ ] **Step 2: 테스트 실행 → FAIL 확인**

  Xcode → `⌘U` 또는 Product → Test
  Expected: `EXPEngine` 타입을 찾을 수 없음 에러

- [ ] **Step 3: EXPEngine 구현**

  ```swift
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
  ```

- [ ] **Step 4: 테스트 재실행 → PASS 확인**

  `⌘U` — 모든 EXPEngineTests 통과 확인

- [ ] **Step 5: 커밋**
  ```bash
  git add AuraWalk/Domain/EXPEngine.swift AuraWalkTests/EXPEngineTests.swift
  git commit -m "feat: implement EXPEngine with TDD (step conversion, milestone bonus, streak multiplier)"
  ```

---

## Task 6: LevelUpEngine 구현 (TDD)

**Files:**
- Create: `AuraWalk/Domain/LevelUpEngine.swift`
- Create: `AuraWalkTests/LevelUpEngineTests.swift`

- [ ] **Step 1: 실패하는 테스트 작성**

  ```swift
  // AuraWalkTests/LevelUpEngineTests.swift
  import Testing
  @testable import AuraWalk

  struct LevelUpEngineTests {
      let expEngine = EXPEngine()

      @Test func noLevelUpWhenEXPInsufficient() {
          let engine = LevelUpEngine(expEngine: expEngine)
          let character = CharacterState()
          character.currentEXP = 100
          character.level = 1
          let result = engine.process(character: character)
          #expect(result == nil)
      }

      @Test func levelUpWhenEXPSufficient() {
          let engine = LevelUpEngine(expEngine: expEngine)
          let character = CharacterState()
          character.currentEXP = 1500  // lv1 requiredEXP
          character.level = 1
          let result = engine.process(character: character)
          #expect(result?.newLevel == 2)
          #expect(result?.didEvolve == false)
      }

      @Test func evolutionAtLevel10() {
          let engine = LevelUpEngine(expEngine: expEngine)
          let character = CharacterState()
          character.level = 9
          character.currentEXP = expEngine.requiredEXP(for: 9)
          let result = engine.process(character: character)
          #expect(result?.newLevel == 10)
          #expect(result?.didEvolve == true)
          #expect(result?.newEvolutionStage == 1)
      }

      @Test func remainingEXPCarriedOver() {
          let engine = LevelUpEngine(expEngine: expEngine)
          let character = CharacterState()
          character.level = 1
          character.currentEXP = 2000  // 1500 required, 500 leftover
          let result = engine.process(character: character)
          #expect(result?.remainingEXP == 500)
      }
  }
  ```

- [ ] **Step 2: 테스트 실행 → FAIL 확인**

- [ ] **Step 3: LevelUpEngine 구현**

  ```swift
  // AuraWalk/Domain/LevelUpEngine.swift
  import Foundation

  struct LevelUpResult {
      let newLevel: Int
      let newEvolutionStage: Int
      let remainingEXP: Int
      let didEvolve: Bool
  }

  final class LevelUpEngine {
      private let expEngine: EXPEngine

      init(expEngine: EXPEngine) {
          self.expEngine = expEngine
      }

      /// 레벨업 처리. 레벨업 없으면 nil 반환.
      func process(character: CharacterState) -> LevelUpResult? {
          let required = expEngine.requiredEXP(for: character.level)
          guard character.currentEXP >= required else { return nil }

          let newLevel = character.level + 1
          let remaining = character.currentEXP - required
          let oldStage = expEngine.evolutionStage(for: character.level)
          let newStage = expEngine.evolutionStage(for: newLevel)
          let didEvolve = newStage > oldStage

          return LevelUpResult(
              newLevel: newLevel,
              newEvolutionStage: newStage,
              remainingEXP: remaining,
              didEvolve: didEvolve
          )
      }

      /// CharacterState에 레벨업 결과 반영
      func apply(result: LevelUpResult, to character: CharacterState) {
          character.level = result.newLevel
          character.evolutionStage = result.newEvolutionStage
          character.currentEXP = result.remainingEXP
      }
  }
  ```

- [ ] **Step 4: 테스트 재실행 → PASS 확인**

- [ ] **Step 5: 커밋**
  ```bash
  git add AuraWalk/Domain/LevelUpEngine.swift AuraWalkTests/LevelUpEngineTests.swift
  git commit -m "feat: implement LevelUpEngine with evolution stage detection"
  ```

---

## Task 7: ShareCardEngine & NotificationEngine

**Files:**
- Create: `AuraWalk/Domain/ShareCardEngine.swift`
- Create: `AuraWalk/Domain/NotificationEngine.swift`

- [ ] **Step 1: ShareCardEngine 작성**

  ```swift
  // AuraWalk/Domain/ShareCardEngine.swift
  import SwiftUI
  import UIKit

  final class ShareCardEngine {

      @MainActor
      func generateCard(level: Int, characterName: String, totalSteps: Int) -> UIImage? {
          let renderer = ImageRenderer(content: ShareCardContent(
              level: level,
              characterName: characterName,
              totalSteps: totalSteps
          ))
          renderer.scale = UIScreen.main.scale
          return renderer.uiImage
      }

      @MainActor
      func share(image: UIImage, from viewController: UIViewController) {
          let activity = UIActivityViewController(
              activityItems: [image],
              applicationActivities: nil
          )
          viewController.present(activity, animated: true)
      }
  }

  // 공유 카드 SwiftUI 뷰 (ImageRenderer 대상)
  private struct ShareCardContent: View {
      let level: Int
      let characterName: String
      let totalSteps: Int

      var body: some View {
          ZStack {
              LinearGradient(
                  colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e")],
                  startPoint: .topLeading, endPoint: .bottomTrailing
              )
              VStack(spacing: 12) {
                  Text("Level \(level) 달성! 🎉")
                      .font(.system(size: 28, weight: .bold))
                      .foregroundColor(.white)
                  Text(characterName)
                      .font(.system(size: 18, weight: .medium))
                      .foregroundColor(.white.opacity(0.8))
                  Text("\(totalSteps.formatted()) 걸음")
                      .font(.system(size: 16))
                      .foregroundColor(.white.opacity(0.6))
                  Text("AuraWalk")
                      .font(.system(size: 12))
                      .foregroundColor(.white.opacity(0.4))
              }
              .padding(32)
          }
          .frame(width: 400, height: 400)
          .clipShape(RoundedRectangle(cornerRadius: 24))
      }
  }

  extension Color {
      init(hex: String) {
          let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
          var int: UInt64 = 0
          Scanner(string: hex).scanHexInt64(&int)
          let r = Double((int >> 16) & 0xFF) / 255
          let g = Double((int >> 8) & 0xFF) / 255
          let b = Double(int & 0xFF) / 255
          self.init(red: r, green: g, blue: b)
      }
  }
  ```

- [ ] **Step 2: NotificationEngine 작성**

  ```swift
  // AuraWalk/Domain/NotificationEngine.swift
  import UserNotifications
  import Foundation

  final class NotificationEngine {

      func requestAuthorization() async throws {
          try await UNUserNotificationCenter.current().requestAuthorization(
              options: [.alert, .sound, .badge]
          )
      }

      /// 오늘 걷기 독려 알림 (오전 9시)
      func scheduleWalkingReminder() {
          let content = UNMutableNotificationContent()
          content.title = "오늘도 걸어볼까요? 👟"
          content.body = "캐릭터가 기다리고 있어요!"
          content.sound = .default

          var dateComponents = DateComponents()
          dateComponents.hour = 9
          dateComponents.minute = 0

          let trigger = UNCalendarNotificationTrigger(
              dateMatching: dateComponents, repeats: true
          )
          let request = UNNotificationRequest(
              identifier: "walking_reminder",
              content: content,
              trigger: trigger
          )
          UNUserNotificationCenter.current().add(request)
      }

      /// 레벨업 알림 (즉시)
      func notifyLevelUp(newLevel: Int) {
          let content = UNMutableNotificationContent()
          content.title = "레벨업! 🎉"
          content.body = "Level \(newLevel)에 도달했어요! 캐릭터를 확인해보세요."
          content.sound = .default

          let request = UNNotificationRequest(
              identifier: "levelup_\(newLevel)_\(Date().timeIntervalSince1970)",
              content: content,
              trigger: nil  // 즉시
          )
          UNUserNotificationCenter.current().add(request)
      }

      func cancelAll() {
          UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
      }
  }
  ```

- [ ] **Step 3: 커밋**
  ```bash
  git add AuraWalk/Domain/ShareCardEngine.swift AuraWalk/Domain/NotificationEngine.swift
  git commit -m "feat: add ShareCardEngine (ImageRenderer) and NotificationEngine (local push)"
  ```

---

## Task 8: HomeViewModel

**Files:**
- Create: `AuraWalk/Presentation/ViewModels/HomeViewModel.swift`

- [ ] **Step 1: HomeViewModel 작성**

  ```swift
  // AuraWalk/Presentation/ViewModels/HomeViewModel.swift
  import Observation
  import SwiftUI
  import WidgetKit

  @Observable
  final class HomeViewModel {
      // State
      var character: CharacterState?
      var todaySteps: Int = 0
      var isLoading: Bool = false
      var showLevelUp: Bool = false
      var levelUpResult: LevelUpResult?
      var errorMessage: String?

      // Dependencies
      private let characterRepo: CharacterRepositoryProtocol
      private let stepRepo: StepRepositoryProtocol
      private let expEngine: EXPEngine
      private let levelUpEngine: LevelUpEngine
      private let notificationEngine: NotificationEngine

      init(
          characterRepo: CharacterRepositoryProtocol,
          stepRepo: StepRepositoryProtocol,
          expEngine: EXPEngine = EXPEngine(),
          levelUpEngine: LevelUpEngine? = nil,
          notificationEngine: NotificationEngine = NotificationEngine()
      ) {
          self.characterRepo = characterRepo
          self.stepRepo = stepRepo
          self.expEngine = expEngine
          self.levelUpEngine = levelUpEngine ?? LevelUpEngine(expEngine: expEngine)
          self.notificationEngine = notificationEngine
      }

      // MARK: - Actions

      func onAppear() async {
          isLoading = true
          defer { isLoading = false }
          do {
              character = try await characterRepo.fetchCharacter()
              await syncSteps()
          } catch {
              errorMessage = error.localizedDescription
          }
      }

      func syncSteps() async {
          do {
              todaySteps = try await stepRepo.fetchTodaySteps()
              await processEXP()
          } catch {
              errorMessage = error.localizedDescription
          }
      }

      // MARK: - EXP 처리

      private func processEXP() async {
          guard let character else { return }
          let streak = character.streakDays
          let newEXP = expEngine.calculateEXP(steps: todaySteps, streak: streak)
          character.currentEXP = newEXP
          character.totalEXP += newEXP

          // 레벨업 체크
          if let result = levelUpEngine.process(character: character) {
              let oldLevel = character.level
              levelUpEngine.apply(result: result, to: character)
              notificationEngine.notifyLevelUp(newLevel: character.level)

              let history = LevelUpHistory(
                  fromLevel: oldLevel,
                  toLevel: character.level,
                  evolutionStage: character.evolutionStage,
                  totalStepsAtEvent: todaySteps
              )
              try? await characterRepo.saveLevelUpHistory(history)

              levelUpResult = result
              showLevelUp = true
          }

          try? await characterRepo.update(character)
          syncWidgetData()
      }

      private func syncWidgetData() {
          guard let character else { return }
          var shared = WidgetSharedData.load()
          shared.todaySteps = todaySteps
          shared.currentLevel = character.level
          shared.currentEXP = character.currentEXP
          shared.requiredEXP = expEngine.requiredEXP(for: character.level)
          shared.characterName = character.name
          shared.evolutionStage = character.evolutionStage
          shared.save()

          // WidgetKit 타임라인 강제 갱신
          Task { @MainActor in
              WidgetCenter.shared.reloadAllTimelines()
          }
      }

      var expProgress: Double {
          guard let character else { return 0 }
          let required = expEngine.requiredEXP(for: character.level)
          return Double(character.currentEXP) / Double(required)
      }

      var lottieFileName: String {
          guard let character else { return "character_idle" }
          if todaySteps > 8000 { return "character_walk" }
          return "character_idle"
      }
  }
  ```

  > Note: WidgetKit import는 별도 모듈이라 `import WidgetKit`을 파일 최상단으로 이동

- [ ] **Step 2: 커밋**
  ```bash
  git add AuraWalk/Presentation/ViewModels/HomeViewModel.swift
  git commit -m "feat: add HomeViewModel with step sync, EXP processing, and level-up detection"
  ```

---

## Task 9: 나머지 ViewModel 구현

**Files:**
- Create: `AuraWalk/Presentation/ViewModels/StatsViewModel.swift`
- Create: `AuraWalk/Presentation/ViewModels/CharacterDexViewModel.swift`
- Create: `AuraWalk/Presentation/ViewModels/SettingsViewModel.swift`

- [ ] **Step 1: StatsViewModel 작성**

  ```swift
  // AuraWalk/Presentation/ViewModels/StatsViewModel.swift
  import Observation
  import Foundation

  @Observable
  final class StatsViewModel {
      var records: [DailyStepRecord] = []
      var levelUpHistory: [LevelUpHistory] = []
      var isLoading = false

      private let stepRepo: StepRepositoryProtocol
      private let characterRepo: CharacterRepositoryProtocol

      init(stepRepo: StepRepositoryProtocol, characterRepo: CharacterRepositoryProtocol) {
          self.stepRepo = stepRepo
          self.characterRepo = characterRepo
      }

      func onAppear() async {
          isLoading = true
          defer { isLoading = false }
          let to = Date.now
          let from = Calendar.current.date(byAdding: .day, value: -30, to: to)!
          records = (try? await stepRepo.fetchRecords(from: from, to: to)) ?? []
          levelUpHistory = (try? await characterRepo.fetchLevelUpHistory()) ?? []
      }

      var totalSteps: Int { records.reduce(0) { $0 + $1.steps } }
      var averageSteps: Int { records.isEmpty ? 0 : totalSteps / records.count }
      var bestDay: DailyStepRecord? { records.max(by: { $0.steps < $1.steps }) }
  }
  ```

- [ ] **Step 2: CharacterDexViewModel 작성**

  ```swift
  // AuraWalk/Presentation/ViewModels/CharacterDexViewModel.swift
  import Observation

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
  ```

- [ ] **Step 3: SettingsViewModel 작성**

  ```swift
  // AuraWalk/Presentation/ViewModels/SettingsViewModel.swift
  import Observation
  import StoreKit

  @Observable
  final class SettingsViewModel {
      var notificationsEnabled: Bool {
          get { UserDefaults.standard.bool(forKey: "notificationsEnabled") }
          set { UserDefaults.standard.set(newValue, forKey: "notificationsEnabled") }
      }
      var isPremium: Bool = false
      var products: [Product] = []
      private let notificationEngine: NotificationEngine

      init(notificationEngine: NotificationEngine = NotificationEngine()) {
          self.notificationEngine = notificationEngine
      }

      func onAppear() async {
          await loadProducts()
          await checkSubscriptionStatus()
      }

      func toggleNotifications() {
          if notificationsEnabled {
              notificationEngine.cancelAll()
          } else {
              notificationEngine.scheduleWalkingReminder()
          }
          notificationsEnabled.toggle()
      }

      private func loadProducts() async {
          products = (try? await Product.products(for: [
              "com.aurawk.premium.monthly",
              "com.aurawk.premium.annual"
          ])) ?? []
      }

      private func checkSubscriptionStatus() async {
          for await result in Transaction.currentEntitlements {
              if case .verified = result { isPremium = true }
          }
      }

      func purchase(_ product: Product) async throws {
          let result = try await product.purchase()
          if case .success(let verification) = result,
             case .verified = verification {
              isPremium = true
          }
      }
  }
  ```

- [ ] **Step 4: 커밋**
  ```bash
  git add AuraWalk/Presentation/ViewModels/
  git commit -m "feat: add StatsViewModel, CharacterDexViewModel, SettingsViewModel"
  ```

---

## Task 10: ContentRootView & 온보딩 흐름

**Files:**
- Create: `AuraWalk/Presentation/Views/ContentRootView.swift`
- Create: `AuraWalk/Presentation/Views/Onboarding/SplashView.swift`
- Create: `AuraWalk/Presentation/Views/Onboarding/OnboardingConceptView.swift`
- Create: `AuraWalk/Presentation/Views/Onboarding/OnboardingCharacterPickView.swift`
- Create: `AuraWalk/Presentation/Views/Onboarding/OnboardingHealthKitView.swift`

- [ ] **Step 1: ContentRootView 작성**

  ```swift
  // AuraWalk/Presentation/Views/ContentRootView.swift
  import SwiftUI

  enum AppPhase {
      case splash, onboarding, main
  }

  struct ContentRootView: View {
      @State private var phase: AppPhase = .splash
      private let hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "onboardingDone")

      var body: some View {
          switch phase {
          case .splash:
              SplashView {
                  phase = hasCompletedOnboarding ? .main : .onboarding
              }
          case .onboarding:
              OnboardingConceptView {
                  phase = .main
                  UserDefaults.standard.set(true, forKey: "onboardingDone")
              }
          case .main:
              MainTabView()
          }
      }
  }
  ```

- [ ] **Step 2: SplashView 작성**

  ```swift
  // AuraWalk/Presentation/Views/Onboarding/SplashView.swift
  import SwiftUI

  struct SplashView: View {
      var onFinish: () -> Void

      var body: some View {
          ZStack {
              Color(hex: "#1a1a2e").ignoresSafeArea()
              VStack(spacing: 16) {
                  Text("✨")
                      .font(.system(size: 72))
                  Text("AuraWalk")
                      .font(.system(size: 36, weight: .bold))
                      .foregroundColor(.white)
                  Text("걷기가 RPG가 되는 순간")
                      .font(.system(size: 16))
                      .foregroundColor(.white.opacity(0.6))
              }
          }
          .task {
              try? await Task.sleep(for: .seconds(1.5))
              onFinish()
          }
      }
  }
  ```

- [ ] **Step 3: OnboardingConceptView 작성**

  ```swift
  // AuraWalk/Presentation/Views/Onboarding/OnboardingConceptView.swift
  import SwiftUI

  struct OnboardingConceptView: View {
      var onNext: () -> Void
      @State private var showCharacterPick = false

      var body: some View {
          if showCharacterPick {
              OnboardingCharacterPickView(onNext: onNext)
          } else {
              ZStack {
                  Color(hex: "#1a1a2e").ignoresSafeArea()
                  VStack(spacing: 32) {
                      Spacer()
                      Text("🚶")
                          .font(.system(size: 80))
                      Text("걸음 수가\n캐릭터를 키운다")
                          .font(.system(size: 28, weight: .bold))
                          .foregroundColor(.white)
                          .multilineTextAlignment(.center)
                      Text("매일 걷는 발걸음이\nEXP가 되어 캐릭터가 성장해요")
                          .font(.system(size: 16))
                          .foregroundColor(.white.opacity(0.6))
                          .multilineTextAlignment(.center)
                      Spacer()
                      Button("시작하기") { showCharacterPick = true }
                          .buttonStyle(.borderedProminent)
                          .tint(Color(hex: "#5856d6"))
                          .font(.system(size: 18, weight: .semibold))
                          .padding(.bottom, 48)
                  }
                  .padding(.horizontal, 32)
              }
          }
      }
  }
  ```

- [ ] **Step 4: OnboardingCharacterPickView 작성**

  ```swift
  // AuraWalk/Presentation/Views/Onboarding/OnboardingCharacterPickView.swift
  import SwiftUI

  struct OnboardingCharacterPickView: View {
      var onNext: () -> Void
      @State private var showHealthKit = false

      var body: some View {
          if showHealthKit {
              OnboardingHealthKitView(onNext: onNext)
          } else {
              ZStack {
                  Color(hex: "#1a1a2e").ignoresSafeArea()
                  VStack(spacing: 32) {
                      Spacer()
                      Text("캐릭터를 선택하세요")
                          .font(.system(size: 24, weight: .bold))
                          .foregroundColor(.white)
                      // MVP: 단일 계열 캐릭터
                      ZStack {
                          RoundedRectangle(cornerRadius: 20)
                              .fill(Color(hex: "#5856d6").opacity(0.3))
                              .frame(width: 160, height: 160)
                          Text("✨")
                              .font(.system(size: 64))
                      }
                      Text("Aurora")
                          .font(.system(size: 20, weight: .semibold))
                          .foregroundColor(.white)
                      Text("신비로운 빛의 존재")
                          .font(.system(size: 14))
                          .foregroundColor(.white.opacity(0.6))
                      Spacer()
                      Button("Aurora 선택") { showHealthKit = true }
                          .buttonStyle(.borderedProminent)
                          .tint(Color(hex: "#5856d6"))
                          .font(.system(size: 18, weight: .semibold))
                          .padding(.bottom, 48)
                  }
                  .padding(.horizontal, 32)
              }
          }
      }
  }
  ```

- [ ] **Step 5: OnboardingHealthKitView 작성**

  ```swift
  // AuraWalk/Presentation/Views/Onboarding/OnboardingHealthKitView.swift
  import SwiftUI

  struct OnboardingHealthKitView: View {
      var onNext: () -> Void
      @State private var isRequesting = false
      private let healthKitSource = HealthKitSource()

      var body: some View {
          ZStack {
              Color(hex: "#1a1a2e").ignoresSafeArea()
              VStack(spacing: 32) {
                  Spacer()
                  Text("❤️")
                      .font(.system(size: 72))
                  Text("걸음 수 읽기 권한")
                      .font(.system(size: 24, weight: .bold))
                      .foregroundColor(.white)
                  Text("캐릭터 성장을 위해\nHealthKit 걸음 수 접근이 필요해요.\n건강 데이터는 기기 밖으로 나가지 않아요.")
                      .font(.system(size: 16))
                      .foregroundColor(.white.opacity(0.6))
                      .multilineTextAlignment(.center)
                  Spacer()
                  Button(isRequesting ? "권한 요청 중..." : "권한 허용하기") {
                      Task {
                          isRequesting = true
                          try? await healthKitSource.requestAuthorization()
                          isRequesting = false
                          onNext()
                      }
                  }
                  .buttonStyle(.borderedProminent)
                  .tint(Color(hex: "#34c759"))
                  .disabled(isRequesting)
                  .font(.system(size: 18, weight: .semibold))
                  Button("나중에") { onNext() }
                      .foregroundColor(.white.opacity(0.4))
                      .padding(.bottom, 48)
              }
              .padding(.horizontal, 32)
          }
      }
  }
  ```

- [ ] **Step 6: 커밋**
  ```bash
  git add AuraWalk/Presentation/Views/
  git commit -m "feat: add splash, onboarding flow (concept, character pick, HealthKit permission)"
  ```

---

## Task 11: MainTabView & HomeView

**Files:**
- Create: `AuraWalk/Presentation/Views/MainTabView.swift`
- Create: `AuraWalk/Presentation/Views/Home/HomeView.swift`

- [ ] **Step 1: MainTabView 작성**

  ```swift
  // AuraWalk/Presentation/Views/MainTabView.swift
  import SwiftUI
  import SwiftData

  struct MainTabView: View {
      @Environment(\.modelContext) private var context

      var body: some View {
          TabView {
              HomeView(viewModel: makeHomeVM())
                  .tabItem { Label("홈", systemImage: "house.fill") }

              StatsView(viewModel: makeStatsVM())
                  .tabItem { Label("기록", systemImage: "chart.bar.fill") }

              CharacterDexView(viewModel: makeCharacterDexVM())
                  .tabItem { Label("도감", systemImage: "book.fill") }

              SettingsView(viewModel: SettingsViewModel())
                  .tabItem { Label("설정", systemImage: "gearshape.fill") }
          }
          .tint(Color(hex: "#5856d6"))
      }

      private func makeHomeVM() -> HomeViewModel {
          let hkSource = HealthKitSource()
          let charRepo = CharacterRepositoryImpl(context: context)
          let stepRepo = StepRepositoryImpl(context: context, healthKitSource: hkSource)
          return HomeViewModel(characterRepo: charRepo, stepRepo: stepRepo)
      }

      private func makeStatsVM() -> StatsViewModel {
          let hkSource = HealthKitSource()
          let charRepo = CharacterRepositoryImpl(context: context)
          let stepRepo = StepRepositoryImpl(context: context, healthKitSource: hkSource)
          return StatsViewModel(stepRepo: stepRepo, characterRepo: charRepo)
      }

      private func makeCharacterDexVM() -> CharacterDexViewModel {
          CharacterDexViewModel(characterRepo: CharacterRepositoryImpl(context: context))
      }
  }
  ```

- [ ] **Step 2: HomeView 작성**

  ```swift
  // AuraWalk/Presentation/Views/Home/HomeView.swift
  import SwiftUI
  import Lottie

  struct HomeView: View {
      @State var viewModel: HomeViewModel

      var body: some View {
          ZStack {
              Color(hex: "#1a1a2e").ignoresSafeArea()

              VStack(spacing: 0) {
                  // 레벨 & 이름
                  HStack {
                      VStack(alignment: .leading, spacing: 4) {
                          Text("Lv.\(viewModel.character?.level ?? 1)")
                              .font(.system(size: 14, weight: .semibold))
                              .foregroundColor(Color(hex: "#5856d6"))
                          Text(viewModel.character?.name ?? "Aurora")
                              .font(.system(size: 22, weight: .bold))
                              .foregroundColor(.white)
                      }
                      Spacer()
                      Text("\(viewModel.todaySteps.formatted()) 걸음")
                          .font(.system(size: 16, weight: .medium))
                          .foregroundColor(.white.opacity(0.7))
                  }
                  .padding(.horizontal, 24)
                  .padding(.top, 16)

                  Spacer()

                  // Lottie 캐릭터
                  LottieView(animation: .named(viewModel.lottieFileName))
                      .playing(loopMode: .loop)
                      .frame(width: 240, height: 240)

                  Spacer()

                  // EXP 바
                  VStack(spacing: 8) {
                      HStack {
                          Text("EXP")
                              .font(.system(size: 13, weight: .semibold))
                              .foregroundColor(.white.opacity(0.5))
                          Spacer()
                          Text("\(viewModel.character?.currentEXP ?? 0) / \(EXPEngine().requiredEXP(for: viewModel.character?.level ?? 1))")
                              .font(.system(size: 13))
                              .foregroundColor(.white.opacity(0.5))
                      }
                      ProgressView(value: viewModel.expProgress)
                          .tint(Color(hex: "#5856d6"))
                          .scaleEffect(x: 1, y: 2)
                  }
                  .padding(.horizontal, 24)
                  .padding(.bottom, 32)
              }
          }
          .task { await viewModel.onAppear() }
          .fullScreenCover(isPresented: $viewModel.showLevelUp) {
              if let result = viewModel.levelUpResult {
                  LevelUpView(result: result) {
                      viewModel.showLevelUp = false
                  }
              }
          }
      }
  }
  ```

- [ ] **Step 3: 커밋**
  ```bash
  git add AuraWalk/Presentation/Views/
  git commit -m "feat: add MainTabView and HomeView with Lottie character and EXP progress bar"
  ```

---

## Task 12: 나머지 화면 구현 (Stats, CharacterDex, LevelUp, ShareCard, Settings)

**Files:**
- Create: `AuraWalk/Presentation/Views/Stats/StatsView.swift`
- Create: `AuraWalk/Presentation/Views/CharacterDex/CharacterDexView.swift`
- Create: `AuraWalk/Presentation/Views/LevelUp/LevelUpView.swift`
- Create: `AuraWalk/Presentation/Views/ShareCard/ShareCardView.swift`
- Create: `AuraWalk/Presentation/Views/Settings/SettingsView.swift`

- [ ] **Step 1: StatsView 작성**

  ```swift
  // AuraWalk/Presentation/Views/Stats/StatsView.swift
  import SwiftUI
  import Charts

  struct StatsView: View {
      @State var viewModel: StatsViewModel

      var body: some View {
          NavigationStack {
              ZStack {
                  Color(hex: "#1a1a2e").ignoresSafeArea()
                  ScrollView {
                      VStack(spacing: 20) {
                          // 요약 카드
                          HStack(spacing: 12) {
                              StatCard(title: "총 걸음", value: viewModel.totalSteps.formatted())
                              StatCard(title: "일평균", value: viewModel.averageSteps.formatted())
                          }
                          .padding(.horizontal, 16)

                          // 30일 차트
                          if !viewModel.records.isEmpty {
                              Chart(viewModel.records) { record in
                                  BarMark(
                                      x: .value("날짜", record.date, unit: .day),
                                      y: .value("걸음", record.steps)
                                  )
                                  .foregroundStyle(Color(hex: "#5856d6"))
                              }
                              .frame(height: 180)
                              .padding(.horizontal, 16)
                          }

                          // 레벨업 기록
                          if !viewModel.levelUpHistory.isEmpty {
                              VStack(alignment: .leading, spacing: 8) {
                                  Text("레벨업 기록")
                                      .font(.system(size: 16, weight: .semibold))
                                      .foregroundColor(.white)
                                      .padding(.horizontal, 16)
                                  ForEach(viewModel.levelUpHistory.prefix(10)) { history in
                                      HStack {
                                          Text("Lv.\(history.fromLevel) → Lv.\(history.toLevel)")
                                              .foregroundColor(.white)
                                          Spacer()
                                          Text(history.occurredAt.formatted(date: .abbreviated, time: .omitted))
                                              .foregroundColor(.white.opacity(0.5))
                                              .font(.system(size: 13))
                                      }
                                      .padding(.horizontal, 16)
                                      .padding(.vertical, 6)
                                  }
                              }
                          }
                      }
                      .padding(.top, 16)
                  }
              }
              .navigationTitle("성장 기록")
              .navigationBarTitleDisplayMode(.large)
              .task { await viewModel.onAppear() }
          }
      }
  }

  private struct StatCard: View {
      let title: String
      let value: String
      var body: some View {
          VStack(spacing: 4) {
              Text(value).font(.system(size: 22, weight: .bold)).foregroundColor(.white)
              Text(title).font(.system(size: 13)).foregroundColor(.white.opacity(0.5))
          }
          .frame(maxWidth: .infinity)
          .padding(16)
          .background(Color.white.opacity(0.07))
          .clipShape(RoundedRectangle(cornerRadius: 14))
      }
  }
  ```

- [ ] **Step 2: LevelUpView 작성**

  ```swift
  // AuraWalk/Presentation/Views/LevelUp/LevelUpView.swift
  import SwiftUI
  import Lottie

  struct LevelUpView: View {
      let result: LevelUpResult
      var onDismiss: () -> Void
      @State private var showShareCard = false

      var body: some View {
          ZStack {
              Color(hex: "#1a1a2e").ignoresSafeArea()

              VStack(spacing: 24) {
                  LottieView(animation: .named(result.didEvolve ? "character_evolve" : "character_levelup"))
                      .playing(loopMode: .playOnce)
                      .frame(width: 200, height: 200)

                  Text(result.didEvolve ? "진화했다! ✨" : "레벨 업! 🎉")
                      .font(.system(size: 32, weight: .bold))
                      .foregroundColor(.white)

                  Text("Level \(result.newLevel)")
                      .font(.system(size: 48, weight: .heavy))
                      .foregroundColor(Color(hex: "#5856d6"))

                  HStack(spacing: 16) {
                      Button("공유하기") { showShareCard = true }
                          .buttonStyle(.borderedProminent)
                          .tint(Color(hex: "#5856d6"))

                      Button("계속하기") { onDismiss() }
                          .buttonStyle(.bordered)
                          .tint(.white)
                  }
              }
          }
          .sheet(isPresented: $showShareCard) {
              ShareCardView(level: result.newLevel)
          }
      }
  }
  ```

- [ ] **Step 3: ShareCardView 작성**

  ```swift
  // AuraWalk/Presentation/Views/ShareCard/ShareCardView.swift
  import SwiftUI

  struct ShareCardView: View {
      let level: Int
      @State private var isSharing = false
      private let engine = ShareCardEngine()

      var body: some View {
          ZStack {
              Color(hex: "#1a1a2e").ignoresSafeArea()
              VStack(spacing: 24) {
                  Text("공유 카드")
                      .font(.system(size: 20, weight: .bold))
                      .foregroundColor(.white)

                  // 미리보기
                  ZStack {
                      LinearGradient(
                          colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e")],
                          startPoint: .topLeading, endPoint: .bottomTrailing
                      )
                      VStack(spacing: 12) {
                          Text("Level \(level) 달성! 🎉")
                              .font(.system(size: 24, weight: .bold)).foregroundColor(.white)
                          Text("AuraWalk")
                              .font(.system(size: 14)).foregroundColor(.white.opacity(0.4))
                      }
                  }
                  .frame(width: 280, height: 280)
                  .clipShape(RoundedRectangle(cornerRadius: 20))

                  Button("Instagram / 카카오톡으로 공유") {
                      Task { @MainActor in
                          guard let image = engine.generateCard(
                              level: level, characterName: "Aurora", totalSteps: 0
                          ) else { return }
                          guard let vc = UIApplication.shared.connectedScenes
                              .compactMap({ $0 as? UIWindowScene })
                              .first?.windows.first?.rootViewController else { return }
                          engine.share(image: image, from: vc)
                      }
                  }
                  .buttonStyle(.borderedProminent)
                  .tint(Color(hex: "#34c759"))
                  .font(.system(size: 16, weight: .semibold))
              }
              .padding(32)
          }
      }
  }
  ```

- [ ] **Step 4: CharacterDexView 작성**

  ```swift
  // AuraWalk/Presentation/Views/CharacterDex/CharacterDexView.swift
  import SwiftUI
  import Lottie

  struct CharacterDexView: View {
      @State var viewModel: CharacterDexViewModel
      let stages = ["새싹", "성장", "각성", "진화", "전설"]

      var body: some View {
          NavigationStack {
              ZStack {
                  Color(hex: "#1a1a2e").ignoresSafeArea()
                  ScrollView {
                      LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                          ForEach(0..<5) { stage in
                              let isUnlocked = viewModel.unlockedStages.contains(stage)
                              VStack(spacing: 8) {
                                  ZStack {
                                      RoundedRectangle(cornerRadius: 16)
                                          .fill(isUnlocked ? Color(hex: "#5856d6").opacity(0.2) : Color.white.opacity(0.05))
                                          .frame(height: 120)
                                      if isUnlocked {
                                          LottieView(animation: .named(viewModel.lottieFile(for: stage)))
                                              .playing(loopMode: .loop)
                                              .frame(width: 80, height: 80)
                                      } else {
                                          Image(systemName: "lock.fill")
                                              .foregroundColor(.white.opacity(0.2))
                                              .font(.system(size: 32))
                                      }
                                  }
                                  Text(stages[stage])
                                      .font(.system(size: 14, weight: .medium))
                                      .foregroundColor(isUnlocked ? .white : .white.opacity(0.3))
                                  Text("Lv.\(stage * 10)+")
                                      .font(.system(size: 12))
                                      .foregroundColor(.white.opacity(0.4))
                              }
                          }
                      }
                      .padding(16)
                  }
              }
              .navigationTitle("캐릭터 도감")
              .task { await viewModel.onAppear() }
          }
      }
  }
  ```

- [ ] **Step 5: SettingsView 작성**

  ```swift
  // AuraWalk/Presentation/Views/Settings/SettingsView.swift
  import SwiftUI

  struct SettingsView: View {
      @State var viewModel: SettingsViewModel

      var body: some View {
          NavigationStack {
              ZStack {
                  Color(hex: "#1a1a2e").ignoresSafeArea()
                  List {
                      Section("알림") {
                          Toggle("걷기 독려 알림", isOn: Binding(
                              get: { viewModel.notificationsEnabled },
                              set: { _ in viewModel.toggleNotifications() }
                          ))
                          .listRowBackground(Color.white.opacity(0.07))
                          .foregroundColor(.white)
                      }

                      Section("프리미엄") {
                          if viewModel.isPremium {
                              Label("프리미엄 구독 중", systemImage: "checkmark.seal.fill")
                                  .foregroundColor(Color(hex: "#5856d6"))
                          } else {
                              ForEach(viewModel.products, id: \.id) { product in
                                  Button("\(product.displayName) — \(product.displayPrice)") {
                                      Task { try? await viewModel.purchase(product) }
                                  }
                                  .foregroundColor(Color(hex: "#5856d6"))
                              }
                          }
                      }
                      .listRowBackground(Color.white.opacity(0.07))
                  }
                  .scrollContentBackground(.hidden)
              }
              .navigationTitle("설정")
              .task { await viewModel.onAppear() }
          }
      }
  }
  ```

- [ ] **Step 6: HealthKitReRequestView 작성 (SCR-011)**

  ```swift
  // AuraWalk/Presentation/Views/Settings/HealthKitReRequestView.swift
  import SwiftUI

  struct HealthKitReRequestView: View {
      var onDismiss: () -> Void
      private let source = HealthKitSource()

      var body: some View {
          ZStack {
              Color(hex: "#1a1a2e").ignoresSafeArea()
              VStack(spacing: 24) {
                  Spacer()
                  Text("⚠️").font(.system(size: 56))
                  Text("걸음 수 접근 권한이 없어요")
                      .font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                  Text("설정 앱 → 건강 → 데이터 접근 및 기기 → AuraWalk에서\n걸음 수를 켜주세요.")
                      .font(.system(size: 15)).foregroundColor(.white.opacity(0.6))
                      .multilineTextAlignment(.center)
                  Button("설정 앱 열기") {
                      if let url = URL(string: UIApplication.openSettingsURLString) {
                          UIApplication.shared.open(url)
                      }
                  }
                  .buttonStyle(.borderedProminent).tint(Color(hex: "#34c759"))
                  Button("나중에") { onDismiss() }
                      .foregroundColor(.white.opacity(0.4))
                  Spacer()
              }
              .padding(.horizontal, 32)
          }
      }
  }
  ```

- [ ] **Step 7: WidgetOnboardingView 작성 (SCR-012)**

  ```swift
  // AuraWalk/Presentation/Views/Settings/WidgetOnboardingView.swift
  import SwiftUI

  struct WidgetOnboardingView: View {
      var onDismiss: () -> Void

      var body: some View {
          ZStack {
              Color(hex: "#1a1a2e").ignoresSafeArea()
              VStack(spacing: 24) {
                  Spacer()
                  Text("🔲").font(.system(size: 56))
                  Text("위젯으로 캐릭터 확인")
                      .font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                  VStack(alignment: .leading, spacing: 12) {
                      Label("홈 화면 길게 누르기", systemImage: "hand.tap.fill")
                      Label("+ 버튼 탭", systemImage: "plus.circle.fill")
                      Label("AuraWalk 검색 후 추가", systemImage: "magnifyingglass")
                  }
                  .font(.system(size: 16)).foregroundColor(.white.opacity(0.8))
                  Button("완료") { onDismiss() }
                      .buttonStyle(.borderedProminent).tint(Color(hex: "#5856d6"))
                  Spacer()
              }
              .padding(.horizontal, 32)
          }
      }
  }
  ```

  `SettingsView`의 List에 섹션 추가:
  ```swift
  Section("위젯") {
      Button("위젯 추가 방법 보기") { showWidgetOnboarding = true }
          .foregroundColor(Color(hex: "#5856d6"))
  }
  .listRowBackground(Color.white.opacity(0.07))
  ```
  `@State private var showWidgetOnboarding = false` 및 `.sheet(isPresented: $showWidgetOnboarding) { WidgetOnboardingView { showWidgetOnboarding = false } }` 추가

- [ ] **Step 8: 빌드 확인**

  `⌘B` — 에러 없이 빌드 성공

- [ ] **Step 9: 커밋**
  ```bash
  git add AuraWalk/Presentation/Views/
  git commit -m "feat: implement all 12 screens including HealthKit re-request and Widget onboarding"
  ```

---

## Task 13: WidgetKit Extension

**Files:**
- Create: `AuraWalkWidget/WidgetEntry.swift`
- Create: `AuraWalkWidget/WidgetViews.swift`
- Create: `AuraWalkWidget/AuraWalkWidget.swift`

- [ ] **Step 1: WidgetEntry 작성**

  ```swift
  // AuraWalkWidget/WidgetEntry.swift
  import WidgetKit

  struct AuraWalkEntry: TimelineEntry {
      let date: Date
      let data: WidgetSharedData
  }
  ```

- [ ] **Step 2: Timeline Provider 작성**

  ```swift
  // AuraWalkWidget/AuraWalkWidget.swift
  import WidgetKit
  import SwiftUI

  struct AuraWalkTimelineProvider: TimelineProvider {
      func placeholder(in context: Context) -> AuraWalkEntry {
          AuraWalkEntry(date: .now, data: WidgetSharedData(
              todaySteps: 6543, currentLevel: 5,
              currentEXP: 8200, requiredEXP: 11392,
              characterName: "Aurora", evolutionStage: 0
          ))
      }

      func getSnapshot(in context: Context, completion: @escaping (AuraWalkEntry) -> Void) {
          completion(AuraWalkEntry(date: .now, data: WidgetSharedData.load()))
      }

      func getTimeline(in context: Context, completion: @escaping (Timeline<AuraWalkEntry>) -> Void) {
          let data = WidgetSharedData.load()
          let entry = AuraWalkEntry(date: .now, data: data)
          // 15분 후 다음 타임라인
          let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: .now)!
          let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
          completion(timeline)
      }
  }

  @main
  struct AuraWalkWidget: Widget {
      let kind = "AuraWalkWidget"

      var body: some WidgetConfiguration {
          StaticConfiguration(kind: kind, provider: AuraWalkTimelineProvider()) { entry in
              AuraWalkWidgetEntryView(entry: entry)
                  .containerBackground(.fill.tertiary, for: .widget)
          }
          .configurationDisplayName("AuraWalk")
          .description("캐릭터 상태와 오늘 걸음 수를 확인하세요.")
          .supportedFamilies([.systemSmall, .systemMedium])
      }
  }
  ```

- [ ] **Step 3: Widget 뷰 작성**

  ```swift
  // AuraWalkWidget/WidgetViews.swift
  import SwiftUI
  import WidgetKit

  struct AuraWalkWidgetEntryView: View {
      let entry: AuraWalkEntry
      @Environment(\.widgetFamily) var family

      var body: some View {
          switch family {
          case .systemSmall: SmallWidgetView(entry: entry)
          case .systemMedium: MediumWidgetView(entry: entry)
          default: SmallWidgetView(entry: entry)
          }
      }
  }

  struct SmallWidgetView: View {
      let entry: AuraWalkEntry
      var progress: Double {
          guard entry.data.requiredEXP > 0 else { return 0 }
          return Double(entry.data.currentEXP) / Double(entry.data.requiredEXP)
      }

      var body: some View {
          ZStack {
              Color(hex: "#1a1a2e")
              VStack(spacing: 6) {
                  Text("✨").font(.system(size: 28))
                  Text("Lv.\(entry.data.currentLevel)")
                      .font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                  Text("\(entry.data.todaySteps.formatted())")
                      .font(.system(size: 13)).foregroundColor(.white.opacity(0.7))
                  ProgressView(value: progress)
                      .tint(Color(hex: "#5856d6"))
                      .scaleEffect(x: 1, y: 1.5)
              }
              .padding(12)
          }
      }
  }

  struct MediumWidgetView: View {
      let entry: AuraWalkEntry
      var stepsToNextLevel: Int {
          max(0, entry.data.requiredEXP - entry.data.currentEXP)
      }

      var body: some View {
          ZStack {
              Color(hex: "#1a1a2e")
              HStack(spacing: 16) {
                  Text("✨").font(.system(size: 48))
                  VStack(alignment: .leading, spacing: 6) {
                      Text(entry.data.characterName)
                          .font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                      Text("Lv.\(entry.data.currentLevel)")
                          .font(.system(size: 13)).foregroundColor(Color(hex: "#5856d6"))
                      Text("오늘 \(entry.data.todaySteps.formatted()) 걸음")
                          .font(.system(size: 13)).foregroundColor(.white.opacity(0.7))
                      Text("레벨업까지 \(stepsToNextLevel.formatted()) EXP")
                          .font(.system(size: 12)).foregroundColor(.white.opacity(0.5))
                  }
                  Spacer()
              }
              .padding(16)
          }
      }
  }
  ```

- [ ] **Step 4: WidgetSharedData를 Widget 타겟에도 추가**

  Xcode: `WidgetSharedData.swift` 파일 선택 → Target Membership → AuraWalkWidget 체크

- [ ] **Step 5: 위젯 실기기 테스트**

  실기기에서 홈화면 길게 누르기 → 위젯 추가 → AuraWalk Small/Medium 확인

- [ ] **Step 6: 커밋**
  ```bash
  git add AuraWalkWidget/
  git commit -m "feat: implement WidgetKit extension with Small/Medium widgets and 15-min timeline"
  ```

---

## Task 14: Integration — StoreKit 2 & E2E 검증

**Files:**
- Modify: `AuraWalk/Presentation/ViewModels/HomeViewModel.swift` (freemium 게이트)

- [ ] **Step 1: App Store Connect에서 인앱 구독 상품 등록**

  App Store Connect → 앱 → 인앱 구매 → 구독 그룹 "AuraWalk Premium"
  - `com.aurawk.premium.monthly` — 월 5,900원
  - `com.aurawk.premium.annual` — 연 39,900원
  - `com.aurawk.character.pack` — 캐릭터 팩 2,900원 (비소모품)

- [ ] **Step 2: 레벨 10 프리미엄 게이트 추가 (HomeViewModel)**

  `HomeViewModel.swift`에 추가:
  ```swift
  var showPremiumGate: Bool = false

  private func processEXP() async {
      guard let character else { return }
      // 레벨 10 이상은 프리미엄 전용 (무료 유저는 게이트 표시)
      if character.level >= 10 {
          let isPremium = await checkPremiumStatus()
          if !isPremium {
              showPremiumGate = true
              return
          }
      }
      // ... 기존 EXP 처리 로직
  }

  private func checkPremiumStatus() async -> Bool {
      for await result in Transaction.currentEntitlements {
          if case .verified = result { return true }
      }
      return false
  }
  ```

- [ ] **Step 3: E2E 검증 체크리스트 실행**

  다음을 실기기에서 직접 확인:
  - [ ] 온보딩 → HealthKit 권한 허용 → 홈화면 걸음 수 표시
  - [ ] 걸음 수 증가 → EXP 바 업데이트 → 레벨업 연출 트리거
  - [ ] 레벨업 → 공유 카드 생성 → UIActivityViewController 표시
  - [ ] 앱 백그라운드 → 위젯 15분 내 업데이트 확인
  - [ ] 설정 → 구독 상품 목록 표시 (Sandbox 환경)

- [ ] **Step 4: 엣지케이스 처리 확인**

  - [ ] HealthKit 권한 거부 시 → SCR-011 재요청 안내 표시
  - [ ] 자정 넘어 첫 실행 시 → 스트릭 날짜 계산 정확성 확인
  - [ ] 앱 삭제 후 재설치 → SwiftData 초기화, 온보딩 재시작

- [ ] **Step 5: tasks.json 완료 상태로 업데이트**

  ```json
  {
    "stage": 3,
    "status": "completed",
    "date_completed": "2026-04-12",
    "current_layer": "done",
    "next_stage": 4
  }
  ```

- [ ] **Step 6: 최종 커밋**
  ```bash
  git add .
  git commit -m "feat: complete Stage 3 - all layers implemented, E2E verified, ready for Stage 4"
  ```

---

## 완료 기준 체크리스트

- [ ] `⌘B` 에러 없이 빌드 성공
- [ ] EXPEngineTests 전체 통과
- [ ] LevelUpEngineTests 전체 통과
- [ ] 실기기에서 걸음 수 읽기 성공
- [ ] 레벨업 연출 실기기 동작
- [ ] 홈/잠금화면 위젯 실시간 반영
- [ ] `tasks.json` status: "completed"
- [ ] → **4단계: 검증 에이전트 팀** 진입
