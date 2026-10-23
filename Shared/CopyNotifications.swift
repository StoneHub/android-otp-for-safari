import UserNotifications

/// No notification contains message text, codes, senders, or account details.
enum CopyNotifications {
    static func deliveredCount() async -> Int {
        let notifications = await UNUserNotificationCenter.current().deliveredNotifications()
        return notifications.filter { $0.request.identifier == "verification-code-copied" }.count
    }

    static func permission() async -> String {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional: return settings.alertSetting == .enabled ? "enabled" : "alerts-disabled"
        case .denied: return "denied"
        case .notDetermined: return "not-requested"
        default: return "unavailable"
        }
    }

    static func requestPermission() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert])
    }

    static func copied() async -> String {
        let state = await permission()
        guard state == "enabled" else { return state }
        let content = UNMutableNotificationContent()
        content.title = "Code copied to clipboard"
        content.body = "Your verification code is ready to paste."
        let request = UNNotificationRequest(identifier: "verification-code-copied", content: content, trigger: nil)
        do {
            try await UNUserNotificationCenter.current().add(request)
            return "scheduled"
        } catch {
            return "failed"
        }
    }
}
