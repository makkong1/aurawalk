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
