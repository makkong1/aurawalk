# 🛠️ AuraWalk 기술 설계 보고서

**작성일**: 2026년 4월 12일
**작성**: 4개 에이전트 팀 (Architecture · iOS · Tech Decision · Backend)
**대상 앱**: AuraWalk — "오늘 걸은 발걸음이 나만의 캐릭터를 키운다, 걷기가 RPG가 되는 순간."

---

## 목차

1. [에이전트 팀 개요](#1-에이전트-팀-개요)
2. [Architecture Agent — 전체 구조 설계](#2-architecture-agent--전체-구조-설계)
3. [Backend Agent — API 및 DB 설계 (조건부)](#3-backend-agent--api-및-db-설계-조건부)
4. [iOS Agent — 화면 구성 및 UX 흐름](#4-ios-agent--화면-구성-및-ux-흐름)
5. [Tech Decision Agent — 핵심 기술 결정](#5-tech-decision-agent--핵심-기술-결정)
6. [최종 기술 스택 요약](#6-최종-기술-스택-요약)
7. [에이전트 팀 합의 사항](#7-에이전트-팀-합의-사항)

---

## 1. 에이전트 팀 개요

| 에이전트 | 역할 | 핵심 산출물 |
|---------|------|-----------|
| Architecture Agent | 전체 구조, 서버 필요 여부, 데이터 흐름 | 아키텍처 다이어그램, 레이어 정의 |
| Backend Agent | API 설계, DB 구조 (서버 필요 시에만 가동) | SwiftData 스키마, 저장 전략 |
| iOS Agent | 화면 구성, UX 흐름, View 계층 구조 | 화면 목록, 내비게이션 플로우, View 계층 |
| Tech Decision Agent | 기술 선택 의사결정 | 기술 선택 근거 + 최종 스택 결정 |

> **결론 선요약**: AuraWalk는 **완전 서버리스 아키텍처**로 MVP를 구현한다. 모든 데이터는 온디바이스에서 처리·저장되며, 외부 의존성은 없다. SwiftUI + SwiftData + Lottie + HealthKit 기반 솔로 개발 최적 스택.

---

## 2. Architecture Agent — 전체 구조 설계

### 2.1 서버 필요 여부 판단

| 기능 | 서버 필요? | 근거 |
|------|-----------|------|
| 걸음 수 수집 | ❌ 불필요 | iOS HealthKit 로컬 API로 완결 |
| EXP 환산 계산 | ❌ 불필요 | 순수 로컬 비즈니스 로직 |
| 캐릭터 레벨업 | ❌ 불필요 | SwiftData 로컬 저장으로 충분 |
| 캐릭터 데이터 저장 | ❌ 불필요 | SwiftData + CloudKit iCloud 동기화 |
| 위젯 갱신 | ❌ 불필요 | WidgetKit + App Group 공유 |
| 공유 카드 생성 | ❌ 불필요 | ImageRenderer로 로컬 이미지 생성 |
| 푸시 알림 (레벨업) | ❌ 불필요 | UNUserNotificationCenter 로컬 알림 |
| 글로벌 랭킹 | ⚡ 선택적 | Post-MVP — 타 유저 비교는 서버 필수 |
| 사용자 인증/계정 | ⚡ 선택적 | Post-MVP — 랭킹 도입 시 ID 관리 필요 |

**판정: MVP 범위에서 자체 서버 불필요 → Backend Agent는 SwiftData 스키마 설계 역할만 담당**

---

### 2.2 전체 아키텍처 다이어그램

```
┌─────────────────────────────────────────────────────────────────────┐
│                          AuraWalk App                               │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │                     Presentation Layer                        │  │
│  │  ┌─────────────┐  ┌──────────────┐  ┌───────────────────┐  │  │
│  │  │  MainView   │  │ CharacterView│  │  ShareCardView    │  │  │
│  │  │ (Dashboard) │  │  (RPG UI)    │  │ (ImageRenderer)   │  │  │
│  │  └──────┬──────┘  └──────┬───────┘  └─────────┬─────────┘  │  │
│  │         └────────────────┴──────────────────────┘            │  │
│  │                          │ @Observable                        │  │
│  │              ┌───────────▼────────────┐                      │  │
│  │              │    ViewModel Layer     │                      │  │
│  │              │  CharacterViewModel    │                      │  │
│  │              │  DashboardViewModel    │                      │  │
│  │              └───────────┬────────────┘                      │  │
│  └──────────────────────────┼───────────────────────────────────┘  │
│                             │                                       │
│  ┌──────────────────────────▼───────────────────────────────────┐  │
│  │                      Domain Layer                             │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐  │  │
│  │  │  EXPEngine   │  │LevelUpEngine │  │  ShareCardEngine │  │  │
│  │  │(steps→EXP)   │  │(EXP→Level)   │  │ (card generator) │  │  │
│  │  └──────┬───────┘  └──────┬───────┘  └────────┬─────────┘  │  │
│  │         └─────────────────┴──────────────────── ┘            │  │
│  │                           │                                   │  │
│  │              ┌────────────▼───────────┐                      │  │
│  │              │    NotificationEngine  │                      │  │
│  │              │  (UNNotificationCenter)│                      │  │
│  │              └────────────────────────┘                      │  │
│  └──────────────────────────┬───────────────────────────────────┘  │
│                             │                                       │
│  ┌──────────────────────────▼───────────────────────────────────┐  │
│  │                       Data Layer                              │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐  │  │
│  │  │HealthKitRepo │  │CharacterRepo │  │  SettingsRepo    │  │  │
│  │  │(HKHealthStore)│  │(SwiftData)   │  │ (UserDefaults)   │  │  │
│  │  └──────────────┘  └──────────────┘  └──────────────────┘  │  │
│  └──────────────────────────────────────────────────────────────┘  │
└────────────────────────────┬────────────────────────────────────────┘
                             │ System Frameworks
        ┌────────────────────┼────────────────────┐
        │                    │                     │
   ┌────▼─────┐      ┌───────▼──────┐     ┌──────▼──────┐
   │HealthKit │      │  WidgetKit   │     │  CloudKit   │
   │(HKQuery) │      │(App Group    │     │ (iCloud     │
   │          │      │ SharedStore) │     │  Backup)    │
   └──────────┘      └──────────────┘     └─────────────┘
```

---

### 2.3 레이어 정의

| 레이어 | 역할 | 포함 모듈 |
|--------|------|---------|
| **Presentation** | UI 렌더링, 사용자 인터랙션 처리 | MainDashboardView, CharacterView, LevelUpAnimationView, ShareCardView, WidgetEntryView |
| **ViewModel** | 상태 관리, UI 바인딩 | CharacterViewModel, DashboardViewModel, ShareViewModel (@Observable + Swift Concurrency) |
| **Domain** | 핵심 비즈니스 로직, 플랫폼 독립 | EXPEngine (걸음→EXP), LevelUpEngine (레벨 판정), ShareCardEngine (카드 생성), NotificationEngine |
| **Repository** | 데이터 소스 추상화 인터페이스 | HealthKitRepository (protocol), CharacterRepository (protocol), SettingsRepository (protocol) |
| **Data Source** | 실제 저장/조회 구현체 | HealthKitDataSource (HKHealthStore), SwiftDataSource, UserDefaultsSource |
| **Infrastructure** | 시스템 프레임워크 연동 | HealthKitManager, WidgetKitBridge (App Group), CloudKitSync, NotificationScheduler |

---

### 2.4 데이터 흐름

```
[걸음 수 수집 — Background 포함]
HealthKit ──HKObserverQuery──► HealthKitRepository
                                      │ StepCount(Int)
                                      ▼
[EXP 계산]
EXPEngine.calculate(steps:, streakDays:)
  공식: EXP = (steps + milestoneBonus) × streakMultiplier
                                      │ DeltaEXP
                                      ▼
[캐릭터 업데이트]
CharacterRepository.apply(deltaEXP:)
  └─► LevelUpEngine.evaluate()
       ├─ 레벨업 없음 → SwiftData 저장
       └─ 레벨업 발생 → LevelUpEvent 방출
                   │
          ┌────────┼──────────────┐
          ▼        ▼              ▼
    [위젯 갱신]  [로컬 알림]  [공유 카드 생성]
    App Group   UNNotif.    ShareCardEngine
    UserDefaults 스케줄링    → UIImage
    업데이트               → UIActivityViewController
    WidgetKit
    Timeline
    reload()
```

---

### 2.5 로컬 데이터 저장 전략

| 데이터 | 저장소 | 이유 |
|--------|--------|------|
| 캐릭터 상태 (레벨, EXP, 누적 걸음) | **SwiftData** | CloudKit 동기화 지원, @Query 통합 |
| 레벨업 이력 로그 | **SwiftData** | 날짜별 이력 쿼리 |
| 일별 걸음 수 캐시 | **SwiftData** | HKQuery 결과 캐싱 |
| 앱 설정 (알림 ON/OFF, 캐릭터 테마) | **UserDefaults** | 단순 Key-Value |
| 위젯 공유 데이터 (현재 레벨, 걸음) | **UserDefaults (App Group)** | WidgetKit은 App Group만 접근 가능 |
| 레벨업 테이블 / 에셋 메타 | **Bundle JSON / Asset Catalog** | 정적 읽기 전용 |
| 생성된 공유 카드 이미지 | **FileManager (tmp)** | 공유 후 즉시 삭제 |
| 향후 계정 토큰 (Post-MVP) | **Keychain** | 보안 자격증명 |

---

## 3. Backend Agent — API 및 DB 설계 (조건부)

> **가동 범위**: 자체 서버 없음. SwiftData 스키마 설계와 App Group 공유 데이터 구조만 담당.

### 3.1 SwiftData 스키마

**모델 1: CharacterState**

| 속성명 | 타입 | 설명 | Nullable |
|-------|------|------|---------|
| `id` | UUID | 고유 식별자 | No |
| `level` | Int | 현재 레벨 | No |
| `currentEXP` | Int | 현재 누적 EXP | No |
| `totalSteps` | Int | 앱 사용 이후 누적 걸음 수 | No |
| `streakDays` | Int | 연속 달성 일수 | No |
| `lastActiveDate` | Date | 마지막 활동 날짜 (스트릭 계산용) | No |
| `characterID` | String | 캐릭터 계열 식별자 | No |
| `createdAt` | Date | 캐릭터 생성 날짜 | No |

**모델 2: DailyStepRecord**

| 속성명 | 타입 | 설명 | Nullable |
|-------|------|------|---------|
| `id` | UUID | 고유 식별자 | No |
| `date` | Date | 날짜 (자정 기준) | No |
| `steps` | Int | 해당일 걸음 수 | No |
| `earnedEXP` | Int | 해당일 획득 EXP | No |
| `streakDay` | Int | 해당일의 스트릭 일수 | No |
| `milestonesAchieved` | [String] | 달성 마일스톤 키 배열 | Yes |

**모델 3: LevelUpHistory**

| 속성명 | 타입 | 설명 |
|-------|------|------|
| `id` | UUID | 고유 식별자 |
| `levelAchieved` | Int | 달성한 레벨 |
| `achievedAt` | Date | 달성 시각 |
| `totalStepsAtTime` | Int | 달성 시점 누적 걸음 수 |

**마이그레이션 전략**: SwiftData VersionedSchema + MigrationPlan (iOS 17.2+ 타겟으로 초기 버그 회피)

---

### 3.2 App Group 공유 데이터 구조 (위젯용)

```swift
// App Group ID: group.com.yourapp.aurawalk
struct SharedStepData: Codable {
    let todaySteps: Int       // 오늘 걸음 수
    let characterLevel: Int   // 현재 레벨
    let currentEXP: Int       // 현재 EXP
    let requiredEXP: Int      // 레벨업까지 필요 EXP
    let streakDays: Int       // 연속 달성 일수
    let lastUpdated: Date     // 마지막 업데이트 시각
}
```

---

### 3.3 Post-MVP 서버 설계 (v1.1 대응)

| 단계 | 기능 | 백엔드 범위 |
|------|------|-----------|
| v1.1 | 글로벌 랭킹 | 리더보드 API, 사용자 점수 저장 |
| v1.1 | 소셜 로그인 | Sign in with Apple → 사용자 ID 관리 |
| v1.2 | 공유 카드 딥링크 | 단축 URL 생성 / Dynamic Links |
| v1.3 | 시즌 이벤트 | 서버 주도 EXP 배율 조정 |

**권장 Post-MVP 스택**: Supabase (PostgreSQL + Auth + Realtime) — 솔로 개발자 최적

---

## 4. iOS Agent — 화면 구성 및 UX 흐름

### 4.1 화면 목록

| 화면 ID | 화면명 | 진입 경로 | 핵심 역할 |
|---------|--------|---------|---------|
| SCR-001 | 스플래시 / 앱 초기화 | 앱 실행 | HealthKit 연결 상태 확인, 온보딩 여부 분기 |
| SCR-002 | 온보딩 A — 컨셉 소개 | 최초 실행 | 앱 핵심 가치(걷기 → 캐릭터 성장) 전달 |
| SCR-003 | 온보딩 B — 캐릭터 선택 | SCR-002 완료 | 단일 계열 캐릭터 첫 대면 · 이름 지정 |
| SCR-004 | 온보딩 C — HealthKit 권한 요청 | SCR-003 완료 | 건강 데이터 접근 동의 획득 |
| SCR-005 | 홈 — 캐릭터 메인 | 온보딩 완료 / 재실행 | 오늘 걸음 수 · EXP · 레벨 실시간 표시 |
| SCR-006 | 성장 기록 — 통계 | 홈 하단 탭 | 주간·월간 걸음 추이, 레벨업 히스토리 |
| SCR-007 | 캐릭터 도감 — 진화 트리 | 홈 하단 탭 | 5단계 진화 경로 시각화 |
| SCR-008 | 레벨업 연출 — 풀스크린 이벤트 | 레벨 조건 달성 시 | 몰입형 진화 연출, 공유 카드 진입점 |
| SCR-009 | 공유 카드 생성 | SCR-008 CTA | 카드 커스터마이징 · SNS 공유 |
| SCR-010 | 설정 | 홈 상단 아이콘 | HealthKit 재연결, 알림 설정 |
| SCR-011 | HealthKit 재요청 안내 | 권한 거부 감지 시 | 권한 거부 상태 복구 유도 |
| SCR-012 | 위젯 온보딩 안내 | 온보딩 완료 직후 1회 | 홈화면·잠금화면 위젯 추가 방법 안내 |

---

### 4.2 내비게이션 플로우

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 [A] 최초 설치 & 온보딩 플로우
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

앱 실행 → SCR-001 스플래시 (isOnboardingComplete?)
     │
     ├─[No]──→ SCR-002 컨셉 소개
     │              ↓
     │          SCR-003 캐릭터 이름 지정
     │              ↓
     │          SCR-004 HealthKit 권한 요청
     │              ↓
     │          SCR-012 위젯 온보딩 안내
     │              ↓
     └─[Yes]──→ SCR-005 홈 (메인)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 [B] 레벨업 이벤트 플로우
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

SCR-005 홈 (EXP 임계값 도달 감지)
     ↓
SCR-008 레벨업 연출 (fullScreenCover)
  · 진화 애니메이션 (Lottie)
  · 새 레벨 / 캐릭터 진화 공개
  · CTA: [공유하기] / [계속하기]
     │
     ├─[공유하기]──→ SCR-009 공유 카드 생성
     │                    ↓
     └─[계속하기]←── 공유 완료/취소 → SCR-005
```

---

### 4.3 View 계층 구조

```
AuraWalkApp (@main)
│
├── @StateObject AppState
├── @StateObject HealthKitManager
│
└── ContentView
     ├── [onboardingComplete == false]
     │    └── OnboardingCoordinatorView
     │         ├── OnboardingConceptPageView    ← SCR-002
     │         ├── CharacterNamingView           ← SCR-003
     │         │    └── LottieAnimationView
     │         ├── HealthKitPermissionView       ← SCR-004
     │         └── WidgetOnboardingView          ← SCR-012
     │
     └── [onboardingComplete == true]
          └── MainTabView
               ├── Tab 0: HomeView              ← SCR-005
               │    ├── HomeNavigationBar
               │    ├── CharacterStageView
               │    │    ├── CharacterSpriteView (Lottie)
               │    │    └── AuraParticleView
               │    ├── StepProgressCardView
               │    │    ├── TodayStepCountLabel
               │    │    ├── EXPProgressBar
               │    │    └── LevelBadgeView
               │    └── QuickShareButton
               │
               ├── Tab 1: GrowthRecordView      ← SCR-006
               │    ├── PeriodSegmentControl
               │    ├── StepChartView (Swift Charts)
               │    └── LevelUpHistoryList
               │
               └── Tab 2: CharacterLibraryView  ← SCR-007
                    ├── EvolutionPathView (5단계 수직 트리)
                    └── CurrentStageDetailView

── Overlay / Sheet 레이어
│
├── LevelUpEventView                            ← SCR-008
│    (fullScreenCover, triggered by AppState.didLevelUp)
│    ├── EvolutionAnimationView (Lottie)
│    ├── NewLevelRevealView
│    └── PostLevelUpActionBar
│
├── ShareCardView                               ← SCR-009
│    ├── CardStylePickerView
│    ├── CardPreviewView (실시간 렌더)
│    └── ShareActionBar (Instagram / 카카오톡)
│
└── SettingsView                                ← SCR-010
     ├── HealthKitStatusRow ──→ SCR-011
     └── NotificationSettingsRow

── WidgetKit Extension (별도 Target)
│
├── AuraWalkWidget (@main)
├── HomeScreenWidgetView (Small / Medium)
│    ├── MiniCharacterView
│    ├── MiniStepCountView
│    └── MiniEXPBarView
└── LockScreenWidgetView (accessoryCircular / Rectangle)
```

---

### 4.4 핵심 UX 원칙

**원칙 1: "걸음이 곧 피드백이다" (Immediate Ambient Feedback)**
- 앱을 열지 않아도 위젯 캐릭터가 걸음 달성률(0 / 33 / 66 / 100%)에 따라 4단계 포즈로 변화
- 홈 진입 시 EXPProgressBar가 0에서 현재 값까지 spring 애니메이션으로 채워짐
- 레벨업 백그라운드 달성 시 딥링크(`aura://levelup`)로 SCR-008 직행

**원칙 2: "레벨업은 의식(儀式)이다" (Ritual Over Notification)**
- SCR-008은 fullScreenCover로 탭바·내비게이션 완전히 가림
- UIImpactFeedbackGenerator(.heavy) + Lottie 애니메이션 키프레임 동기화
- 진화 연출 3단 구성: 현재 캐릭터 소멸 → 빛 번짐 파티클 → 새 형태 등장
- 공유 카드 CTA는 2초 딜레이 후 노출 (감동 소멸 전 공유 충동 유도)

**원칙 3: "공유 카드가 자랑거리가 되어야 한다" (Share-Worthy by Design)**
- ImageRenderer로 2× 해상도 PNG 추출, Instagram Stories 9:16 / 카카오 1:1 두 가지 레이아웃
- 카드 요소 우선순위: 캐릭터 > 레벨 숫자 > 걸음 수 > AuraWalk 브랜딩(하단 10%)
- 캐릭터 진화 단계와 연동된 팔레트·배경 패턴 자동 변경

**원칙 4: "마찰을 걷기 전에 제거한다" (Zero-Friction Cold Start)**
- HKObserverQuery + enableBackgroundDelivery로 앱 종료 중에도 EXP 반영
- SCR-001 스플래시는 최대 1.2초 안에 전환
- HKAnchoredObjectQuery 실시간 스트림으로 걷는 중 앱 열면 숫자 올라가는 것 직접 확인 가능

---

### 4.5 HealthKit 권한 요청 UX

**요청 시점**: SCR-003 캐릭터 이름을 지은 직후 → 심리적 투자 최대화 시점

```
SCR-004 화면 구성:
┌────────────────────────────────────────┐
│  [캐릭터 일러스트 — 기다리는 포즈]     │
│                                        │
│  "{이름}이(가) 당신의                  │
│   발걸음을 기다리고 있어요"            │
│                                        │
│  ✓ 오늘 걸음 수 자동 측정             │
│  ✓ 데이터는 기기 밖으로 나가지 않음  │
│  ✓ 언제든 설정에서 변경 가능         │
│                                        │
│  [건강 데이터 연결하기]  ← Primary    │
│  [나중에 연결하기]       ← 텍스트 링크 │
└────────────────────────────────────────┘
```

**거부 후 복구**: 비강압적 3단계 (홈 인라인 배너 → 설정 탭 유도 → 앱 복귀 시 자동 감지)

---

## 5. Tech Decision Agent — 핵심 기술 결정

### 5.1 결정 1: UI 프레임워크

**결론: SwiftUI 채택**

Widget은 SwiftUI 전용이므로 UIKit 선택 시 두 프레임워크 병행 비효율 발생. RPG 애니메이션은 SpriteView / Lottie로 위임하고 나머지 UI는 SwiftUI 통일.

**예외**: 레벨업 파티클 이펙트는 CAEmitterLayer를 UIViewRepresentable로 래핑 적용.

---

### 5.2 결정 2: 캐릭터 렌더링 방식

**결론: Lottie 주력 + PNG 보조**

| 방식 | 퀄리티 | 앱 용량 | 개발 공수 | 판정 |
|------|-------|---------|---------|------|
| PNG 스프라이트 | 중간 | ⚠️ 높음 (50~100MB+) | 낮음 | ❌ 용량 위험 |
| **Lottie 벡터** | **높음** | **낮음 (1~5MB/애니)** | **낮음** | **✅ 채택** |
| SpriteKit | 최고 | 중간 | 높음 | ❌ 오버엔지니어링 |

- lottie-ios 5.x LottieView가 SwiftUI 네이티브 완전 지원
- 레벨업 풀스크린 이펙트만 CAEmitterLayer 병행

---

### 5.3 결정 3: HealthKit 백그라운드 동기화 전략

**결론: HKObserverQuery + App Group UserDefaults + WidgetKit 15분 타임라인**

**실제 제약사항**
- `enableBackgroundDelivery`는 배터리/메모리 상황에 따라 수 분~수십 분 지연 가능
- WidgetKit 타임라인 업데이트 예산: 하루 약 40~70회 (Apple 비공개)
- 15~30분 간격 갱신이 현실적 최적

**"거의 실시간"처럼 느껴지게 하는 전략**

| 전략 | 설명 |
|------|------|
| Foreground 즉시 갱신 | 앱 진입 시 HKStatisticsQuery 즉시 실행 → 위젯 reload |
| Background Delivery | 걸음 발생 감지 시 App Group 업데이트 후 reload |
| 타임라인 예측 설계 | 15분 간격 미래 엔트리 사전 삽입 |
| 시각적 완충 | 마지막 업데이트 시각 표시로 기대치 관리 |

---

### 5.4 결정 4: EXP 밸런스 알고리즘

**결론: 지수 곡선(1.6) + 구간 마일스톤 보너스 + 스트릭 배율**

```swift
// 레벨별 필요 EXP
requiredEXP(level) = 1000 × (level ^ 1.6) + 500 × level

// 예시
Lv.1→2  : 1,500 EXP  (약 1일)
Lv.5→6  : 10,350 EXP (약 3일)
Lv.10→11: 34,100 EXP (약 1주)

// EXP 환산
func calculateEXP(steps: Int, streakDays: Int) -> Int {
    let milestoneBonus: Int
    switch steps {
    case 5000..<8000:  milestoneBonus = 500
    case 8000..<10000: milestoneBonus = 1000
    case 10000...:     milestoneBonus = 2000
    default:           milestoneBonus = 0
    }
    let streakMultiplier = min(1.0 + Double(streakDays) * 0.05, 1.5)
    return Int(Double(steps + milestoneBonus) * streakMultiplier)
}
```

**보조 EXP 시스템**

| 시스템 | EXP | 조건 |
|--------|-----|------|
| 일일 만보 달성 | +2,000 | 10,000보 초과 시 |
| 주간 미션 (주 5일 5,000보+) | +10,000 | 주당 1회 |
| 스트릭 보너스 | +5% per day (최대 50%) | 연속 달성 배율 |
| 첫 걸음 (온보딩 첫날) | +3,000 | 1회 |
| 개인 최고 기록 갱신 | +1,500 | 동기 부여 |

---

### 5.5 결정 5: 로컬 저장소 및 상태 관리

**결론: SwiftData + @Observable 채택 (iOS 17.2+ 타겟팅)**

| 항목 | SwiftData | Core Data |
|------|-----------|-----------|
| 문법 | @Model 매크로, Swift 네이티브 | NSManagedObject, ObjC 유산 |
| SwiftUI 통합 | @Query 매크로로 완벽 통합 | @FetchRequest |
| 안정성 | iOS 17.2+ 권장 (17.0은 버그) | 검증된 안정성 |
| 학습 곡선 | 낮음 | 높음 |

- iOS 17+ 전용 앱이므로 Core Data 하위 호환성 이점 없음
- @Observable은 변경된 프로퍼티만 뷰 갱신 → 걸음 수 빈번한 업데이트 시 성능 유리

---

## 6. 최종 기술 스택 요약

| 카테고리 | 선택 기술 | 버전/비고 |
|---------|----------|---------|
| **언어** | Swift | 6.0 (Strict Concurrency) |
| **UI 프레임워크** | SwiftUI | iOS 17+ 전용 |
| **캐릭터 애니메이션** | Lottie (주력) + PNG (아이콘) | lottie-ios 5.x |
| **특수 이펙트** | CAEmitterLayer (UIViewRepresentable) | 레벨업 파티클 |
| **아키텍처** | MVVM + Domain Layer | @Observable, async/await |
| **로컬 DB** | SwiftData | iOS 17.2+ 타겟, CloudKit 동기화 |
| **상태 관리** | @Observable 매크로 | Swift 5.9+ |
| **걸음 수 수집** | HealthKit + enableBackgroundDelivery | HKObserverQuery |
| **위젯** | WidgetKit (SwiftUI) | 15~30분 타임라인 |
| **위젯 데이터 공유** | UserDefaults (App Group) | 앱 ↔ 위젯 단일 진실 소스 |
| **알림** | UNUserNotificationCenter | 로컬 알림, 푸시 서버 불필요 |
| **공유 카드** | ImageRenderer + UIActivityViewController | 9:16 / 1:1 두 가지 레이아웃 |
| **구독** | StoreKit 2 | iOS 15+ Transaction API |
| **EXP 곡선** | 지수 1.6 + 마일스톤 + 스트릭 배율 | BASE=1000 |
| **최소 지원 버전** | iOS 17.2 | SwiftData 안정성 확보 |

---

## 7. 에이전트 팀 합의 사항

### 7.1 팀 내 논쟁 해결 기록

**논쟁 1: SwiftData vs Core Data**
- iOS Agent 주장: SwiftData가 SwiftUI와 통합성 우수
- Backend Agent 주장: SwiftData iOS 17.0 버그 이슈
- **합의**: iOS 17.2 최소 타겟으로 SwiftData 채택. 17.2에서 관계 객체 크래시 등 주요 버그 수정 확인.

**논쟁 2: Lottie vs SpriteKit**
- iOS Agent 주장: SpriteKit이 RPG 감성 표현에 더 적합
- Tech Decision Agent 주장: SpriteKit은 솔로 6~7주 MVP에서 오버엔지니어링
- **합의**: Lottie 주력, 레벨업 파티클 이펙트만 CAEmitterLayer로 제한 적용.

**논쟁 3: WidgetKit 갱신 주기**
- Architecture Agent 주장: 걸음 수 실시간 반영을 위해 최소 주기 설정
- Tech Decision Agent 주장: 하루 40~70회 예산 제한, 과도 호출 시 시스템 throttle
- **합의**: 15분 타임라인 + 앱 진입 시 강제 동기화 + "마지막 업데이트" 시각 표시로 기대치 관리.

### 7.2 다음 단계 (3단계 개발 에이전트 팀에 전달)

| 전달 항목 | 담당 다음 에이전트 | 우선순위 |
|---------|---------------|--------|
| SwiftData 모델 구현 | iOS Dev Agent | 🔴 High |
| HealthKit 연동 구현 | iOS Dev Agent | 🔴 High |
| EXPEngine 구현 및 테스트 | iOS Dev Agent | 🔴 High |
| WidgetKit Extension 구현 | iOS Dev Agent | 🔴 High |
| Lottie 에셋 연동 | iOS Dev Agent + Design Agent | 🟡 Medium |
| 레벨업 연출 구현 | iOS Dev Agent | 🟡 Medium |
| 공유 카드 ImageRenderer 구현 | iOS Dev Agent | 🟡 Medium |
| StoreKit 2 구독 구현 | iOS Dev Agent | 🟢 Low |

---

*본 보고서는 AuraWalk 1단계 아이디어 선정 보고서(2026-04-12)를 기반으로 Architecture · Backend · iOS · Tech Decision 에이전트 팀이 공동 작성하였습니다.*
