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

private extension Color {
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
