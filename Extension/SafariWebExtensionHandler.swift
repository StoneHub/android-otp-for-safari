import AppKit
import FoundationModels
import SafariServices

actor OTPWorker {
    static let shared = OTPWorker()
    func handle(_ message: [String: Any]) async -> [String: Any] {
        let appRunning = await MainActor.run {
            NSWorkspace.shared.runningApplications.contains { $0.bundleIdentifier == "dev.monroe.SafariOTPPrototype" }
        }
        let notifications = await CopyNotifications.permission()
        if message["action"] as? String == "setEnabled", let enabled = message["enabled"] as? Bool {
            await ClipboardGate.shared.setEnabled(enabled)
            let available: Bool
            if case .available = SystemLanguageModel.default.availability { available = true } else { available = false }
            return ["ok": true, "automaticCopyEnabled": enabled, "state": enabled ? "enabled" : "paused",
                    "availability": available ? "available" : "unavailable", "setupAppRunning": appRunning, "notifications": notifications]
        }
        let enabled = await ClipboardGate.shared.enabled
        let availability = SystemLanguageModel.default.availability
        guard case .available = availability else {
            return ["ok": false, "state": "model-unavailable", "availability": String(describing: availability), "setupAppRunning": appRunning, "automaticCopyEnabled": enabled]
        }
        if message["action"] as? String == "status" {
            return ["ok": true, "state": enabled ? "ready" : "paused", "availability": "available", "setupAppRunning": appRunning, "automaticCopyEnabled": enabled, "notifications": notifications,
                    "deliveredCopyNotifications": await CopyNotifications.deliveredCount()]
        }
        guard message["action"] as? String == "extractAndCopy",
              let id = message["requestID"] as? String,
              let text = message["text"] as? String, !text.isEmpty, text.utf8.count <= 4096,
              let deadline = message["deadline"] as? Double, deadline > Date().timeIntervalSince1970 * 1000,
              let source = message["source"] as? String, allowedSources.contains(source) else {
            return ["ok": false, "state": "invalid-or-expired-request"]
        }
        guard await ClipboardGate.shared.begin(id: id, deadline: deadline) else {
            return ["ok": false, "state": enabled ? "stale-result" : "paused"]
        }
        let started = Date()
        do {
            let code = try await OTPExtractor().extract(from: text)
            guard !code.isEmpty else { return ["ok": true, "state": "no-code", "source": source] }
            let permitted = code.range(of: "^[A-Za-z0-9]{4,10}$", options: .regularExpression) != nil
            let hasDigit = code.contains { $0.isNumber }
            guard permitted, hasDigit, text.range(of: code, options: .literal) != nil else {
                return ["ok": false, "state": "rejected-unverifiable-code"]
            }
            let state = await ClipboardGate.shared.copy(code, id: id, deadline: deadline)
            let notification = state == "copied" ? await CopyNotifications.copied() : "not-sent"
            return ["ok": state == "copied", "state": state, "source": source,
                    "codeLength": code.count, "latencyMS": Int(Date().timeIntervalSince(started) * 1000),
                    "setupAppRunning": appRunning, "backgroundTab": message["backgroundTab"] as? Bool ?? false,
                    "receivedAt": ISO8601DateFormatter().string(from: Date()), "notification": notification]
        } catch {
            return ["ok": false, "state": "model-error", "errorType": String(reflecting: type(of: error)),
                    "errorCase": Mirror(reflecting: error).children.first?.label ?? "unknown",
                    "setupAppRunning": appRunning, "backgroundTab": message["backgroundTab"] as? Bool ?? false,
                    "source": source, "receivedAt": ISO8601DateFormatter().string(from: Date())]
        }
    }

    private var allowedSources: Set<String> {
        #if DEBUG
        return ["google-messages", "synthetic-fixture"]
        #else
        return ["google-messages"]
        #endif
    }
}

final class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {
    func beginRequest(with context: NSExtensionContext) {
        guard let item = context.inputItems.first as? NSExtensionItem,
              let message = item.userInfo?[SFExtensionMessageKey] as? [String: Any] else {
            context.completeRequest(returningItems: nil)
            return
        }
        Task {
            let result = await OTPWorker.shared.handle(message)
            let response = NSExtensionItem()
            response.userInfo = [SFExtensionMessageKey: result]
            context.completeRequest(returningItems: [response])
        }
    }
}
