# AuraWalk 3단계 개발 설계 스펙

**날짜:** 2026-04-12  
**앱:** AuraWalk (걸음 수 RPG 캐릭터 성장 앱)  
**단계:** 3단계 — 개발 에이전트 팀  
**전제:** 1단계(아이디어 선정), 2단계(기술 설계) 완료

---

## 1. 개요

### 앱 핵심 루프
걸음 수(HealthKit) → EXP 환산 → 캐릭터 레벨업/진화 → 공유 카드 바이럴

### 기술 스택
- **언어:** Swift 6.0
- **UI:** SwiftUI (iOS 17.2+)
- **DB:** SwiftData
- **상태 관리:** @Observable
- **캐릭터 렌더링:** Lottie (lottie-ios 5.x) — LottieFiles 무료 에셋으로 MVP 진행
- **HealthKit:** HKObserverQuery + enableBackgroundDelivery
- **Widget:** WidgetKit (App Group UserDefaults 공유)
- **공유:** ImageRenderer + UIActivityViewController
- **구독:** StoreKit 2
- **서버:** 없음 (완전 로컬 MVP)

---

## 2. 아키텍처

### 패턴
MVVM + Domain Layer

### 레이어 의존성 (단방향)
```
Presentation (SwiftUI Views)
    ↓
ViewModel (@Observable)
    ↓
Domain (Engine Protocols)
    ↓
Repository (Protocol 추상화)
    ↓
Data Source (SwiftData / HealthKit / UserDefaults)
```

### 에이전트 구성
| 에이전트 | 역할 | 상태 |
|---|---|---|
| Task Planner Agent | 작업 분해, 배분 총괄 | 활성 |
| iOS Dev Agent | 전체 구현 담당 | 활성 |
| Backend Dev Agent | 서버리스 MVP — 비활성 | 비활성 |
| Integration Agent | 모듈 연결 & E2E 검증 | 활성 |

---

## 3. 파일 구조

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
│   │   ├── CharacterRepository.swift        # Protocol
│   │   ├── StepRepository.swift             # Protocol
│   │   ├── CharacterRepositoryImpl.swift
│   │   └── StepRepositoryImpl.swift
│   └── Sources/
│       ├── HealthKitSource.swift
│       └── SwiftDataSource.swift
├── Domain/
│   ├── EXPEngine.swift
│   ├── LevelUpEngine.swift
│   ├── ShareCardEngine.swift
│   ├── NotificationEngine.swift
│   └── LevelTable.json
├── Presentation/
│   ├── ViewModels/
│   │   ├── HomeViewModel.swift
│   │   ├── StatsViewModel.swift
│   │   ├── CharacterDexViewModel.swift
│   │   └── SettingsViewModel.swift
│   └── Views/
│       ├── Onboarding/
│       ├── Home/
│       ├── Stats/
│       ├── CharacterDex/
│       ├── LevelUp/
│       ├── ShareCard/
│       └── Settings/
└── Resources/
    ├── Lotties/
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

## 4. 핵심 인터페이스

### StepRepositoryProtocol
```swift
protocol StepRepositoryProtocol {
    func fetchTodaySteps() async throws -> Int
    func fetchSteps(for date: Date) async throws -> Int
    func save(_ record: DailyStepRecord) async throws
}
```

### EXPEngineProtocol
```swift
protocol EXPEngineProtocol {
    func calculateEXP(steps: Int, streak: Int) -> Int
    func requiredEXP(for level: Int) -> Int
    func checkLevelUp(current: CharacterState) -> Int?
}
```

### CharacterRepositoryProtocol
```swift
protocol CharacterRepositoryProtocol {
    func fetchCharacter() async throws -> CharacterState
    func update(_ state: CharacterState) async throws
    func fetchLevelUpHistory() async throws -> [LevelUpHistory]
}
```

### WidgetSharedData (App Group)
```swift
struct WidgetSharedData {
    var todaySteps: Int
    var currentLevel: Int
    var currentEXP: Int
    var requiredEXP: Int
    var characterName: String
}
```

---

## 5. EXP 알고리즘

- **기본 환산:** 1걸음 = 1 EXP
- **마일스톤 보너스:** 5,000~7,999보 +500 / 8,000~9,999보 +1,000 / 10,000보+ +2,000
- **스트릭 배율:** `min(1.0 + streakDays × 0.05, 1.5)`
- **레벨 요구 EXP:** `1000 × (level ^ 1.6) + 500 × level`

| 레벨 구간 | 필요 EXP | 예상 소요 |
|---|---|---|
| Lv1 → 2 | 1,500 EXP | ~1일 |
| Lv5 → 6 | 10,350 EXP | ~3일 |
| Lv10 → 11 | 34,100 EXP | ~1주 |

---

## 6. 개발 실행 계획

### 방식: Strict Sequential (완전 순차 레이어)

| 주차 | 에이전트 | 레이어 | 완료 기준 |
|---|---|---|---|
| 0주 | Task Planner | 사전 준비 | Xcode 프로젝트 + 에셋 + LevelTable.json 준비 |
| 1~2주 | iOS Dev | Data Layer | 실기기 걸음 수 읽기 + SwiftData 저장/조회 성공 |
| 2~3주 | iOS Dev | Domain Layer | EXPEngine 단위 테스트 전체 통과 |
| 3~6주 | iOS Dev | Presentation Layer | 온보딩→홈→레벨업→공유 전체 흐름 실기기 동작 |
| 6주 | iOS Dev | WidgetKit Extension | 홈/잠금화면 위젯 실시간 반영 확인 |
| 6~7주 | Integration | 통합 & StoreKit 2 | 온보딩부터 구독 전환까지 전체 플로우 무결성 |

---

## 7. 태스크 목록 (~48개)

### 0주차 — Task Planner (사전 준비)
- [ ] Xcode 프로젝트 스캐폴딩 (Main + Widget 타겟)
- [ ] App Group ID 설정 (`group.com.aurawk.shared`)
- [ ] LottieFiles 무료 에셋 5종 선정 & 번들 추가
- [ ] LevelTable.json 생성 (lv1~50 EXP 테이블)
- [ ] SwiftPackage 추가: lottie-ios 5.x
- [ ] tasks.json 초기화

### 1~2주차 — iOS Dev (Data Layer)
- [ ] SwiftData 모델 구현: `CharacterState`
- [ ] SwiftData 모델 구현: `DailyStepRecord`
- [ ] SwiftData 모델 구현: `LevelUpHistory`
- [ ] `StepRepositoryProtocol` 정의
- [ ] `CharacterRepositoryProtocol` 정의
- [ ] `HealthKitSource` 구현 (HKObserverQuery + Background Delivery)
- [ ] `SwiftDataSource` 구현
- [ ] `StepRepositoryImpl` 구현
- [ ] `CharacterRepositoryImpl` 구현
- [ ] App Group UserDefaults 키 정의 (`WidgetSharedData`)
- [ ] `RepositoryTests` 작성 & 통과
- [ ] 실기기 걸음 수 읽기 확인

### 2~3주차 — iOS Dev (Domain Layer)
- [ ] `EXPEngine` 구현 (환산식, 마일스톤 보너스, 스트릭 배율)
- [ ] `LevelUpEngine` 구현 (레벨업 감지, 진화 트리거)
- [ ] `ShareCardEngine` 구현 (ImageRenderer 래퍼)
- [ ] `NotificationEngine` 구현 (로컬 알림)
- [ ] `EXPEngineTests` 작성 & 통과 (lv1→10 시뮬레이션)
- [ ] `LevelUpEngineTests` 작성 & 통과

### 3~6주차 — iOS Dev (Presentation Layer)
- [ ] SCR-001: 스플래시
- [ ] SCR-002: 온보딩 A (컨셉 소개)
- [ ] SCR-003: 온보딩 B (캐릭터 선택)
- [ ] SCR-004: 온보딩 C (HealthKit 권한)
- [ ] SCR-005: 홈 (Lottie 캐릭터 메인)
- [ ] SCR-006: 성장 기록 통계
- [ ] SCR-007: 캐릭터 도감 (진화 트리)
- [ ] SCR-008: 레벨업 풀스크린 연출
- [ ] SCR-009: 공유 카드 생성
- [ ] SCR-010: 설정
- [ ] SCR-011: HealthKit 재요청 안내
- [ ] SCR-012: 위젯 온보딩 안내
- [ ] HomeViewModel 구현
- [ ] StatsViewModel 구현
- [ ] CharacterDexViewModel 구현
- [ ] SettingsViewModel 구현

### 6주차 — iOS Dev (WidgetKit Extension)
- [ ] Widget Entry / Timeline Provider 구현
- [ ] Small 위젯 뷰 구현
- [ ] Medium 위젯 뷰 구현
- [ ] App Group 동기화 + 15분 타임라인
- [ ] 앱 진입 시 강제 `WidgetCenter.reloadAll()`
- [ ] 홈/잠금화면 동작 확인

### 6~7주차 — Integration
- [ ] StoreKit 2 구독 플로우 (무료→레벨10→7일 트라이얼→5,900원)
- [ ] HealthKit→EXPEngine→UI 전체 E2E 검증
- [ ] Widget ↔ 앱 데이터 동기화 검증
- [ ] 공유 카드 → 카카오/Instagram 공유 테스트
- [ ] 엣지케이스: HealthKit 권한 거부 처리
- [ ] 엣지케이스: 날짜 변경(자정) EXP 처리

---

## 8. 다음 단계

3단계 완료 후 → **4단계: 검증 에이전트 팀** (Test / Security / Performance Agent)
