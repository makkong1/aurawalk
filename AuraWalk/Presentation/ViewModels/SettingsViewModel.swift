// AuraWalk/Presentation/ViewModels/SettingsViewModel.swift
import Observation
import StoreKit

@MainActor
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
