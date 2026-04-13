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
