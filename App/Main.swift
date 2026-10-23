import AppKit
import SafariServices
import FoundationModels
import UserNotifications

@main
struct PrototypeMain {
    static func main() {
        let app = NSApplication.shared
        let delegate = SetupDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        app.run()
        _ = delegate
    }
}

final class SetupDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    private var window: NSWindow!
    private let modelStatus = NSTextField(wrappingLabelWithString: "Checking Apple Intelligence…")
    private let extensionStatus = NSTextField(wrappingLabelWithString: "Checking Safari extension…")
    private let notificationStatus = NSTextField(wrappingLabelWithString: "Checking copy notifications…")
    private let settingsStatus = NSTextField(wrappingLabelWithString: "")
    func applicationDidFinishLaunching(_ notification: Notification) {
        UNUserNotificationCenter.current().delegate = self
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 18
        let title = NSTextField(labelWithString: "Android OTP for Safari")
        title.font = .boldSystemFont(ofSize: 23)
        let icon = NSImageView(image: NSImage(named: NSImage.applicationIconName) ?? NSImage())
        icon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([icon.widthAnchor.constraint(equalToConstant: 64), icon.heightAnchor.constraint(equalToConstant: 64)])
        let heading = NSStackView(views: [icon, title])
        heading.spacing = 14
        let installStatus = NSTextField(wrappingLabelWithString: Bundle.main.bundleURL.deletingLastPathComponent().path == "/Applications"
            ? "Installed in Applications. After an update, reload your Google Messages tab."
            : "Copy this app to Applications before enabling it. Keep one installed copy to avoid duplicate extensions.")
        installStatus.font = .systemFont(ofSize: 12)
        installStatus.textColor = .secondaryLabelColor
        modelStatus.font = .systemFont(ofSize: 13, weight: .medium)
        extensionStatus.font = .systemFont(ofSize: 13)
        settingsStatus.font = .systemFont(ofSize: 12)
        settingsStatus.textColor = .secondaryLabelColor
        let description = NSTextField(wrappingLabelWithString: "1. Enable the extension in Safari settings and allow Google Messages only.\n2. Sign in to Google Messages and leave the conversation list open.\n3. Quit this setup app. Safari handles new previews and Apple’s local model selects a verification code for your clipboard.\n\nCopying replaces your clipboard. Use the Safari toolbar popup to pause or resume and check status. Existing messages are baselined; message text and codes are not saved or logged.\n\nEarly preview: real-message reliability, long idle and sleep recovery are still being validated.")
        description.font = .systemFont(ofSize: 14)
        let enable = NSButton(title: "Open Safari Extension Settings", target: self, action: #selector(settings))
        let messages = NSButton(title: "Open Google Messages", target: self, action: #selector(openMessages))
        let quit = NSButton(title: "Quit Setup App", target: self, action: #selector(quitApp))
        let refresh = NSButton(title: "Check Setup", target: self, action: #selector(refreshReadiness))
        let actions = NSStackView(views: [enable, messages])
        actions.spacing = 10
        let notifications = NSButton(title: "Enable Copy Notifications", target: self, action: #selector(enableNotifications))
        let finish = NSStackView(views: [refresh, notifications, quit])
        finish.spacing = 10
        [heading, installStatus, modelStatus, extensionStatus, notificationStatus, description, actions, settingsStatus, finish].forEach(stack.addArrangedSubview)
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 610, height: 620), styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "Android OTP for Safari — Setup"
        window.contentView!.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: window.contentView!.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: window.contentView!.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: window.contentView!.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: window.contentView!.bottomAnchor, constant: -24)
        ])
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        refreshReadiness()
    }
    func applicationDidBecomeActive(_ notification: Notification) { refreshReadiness() }
    @objc private func refreshReadiness() {
        Task {
            let state = await CopyNotifications.permission()
            notificationStatus.stringValue = state == "enabled"
                ? "Copy notifications: Enabled. Codes and message text stay out of alerts."
                : "Copy notifications: \(state). Enable below, or check System Settings → Notifications."
        }
        switch SystemLanguageModel.default.availability {
        case .available: modelStatus.stringValue = "Apple Intelligence: Ready on this Mac."
        case .unavailable(.deviceNotEligible): modelStatus.stringValue = "Apple Intelligence: This Mac is not eligible. An Apple Intelligence capable Mac is required."
        case .unavailable(.appleIntelligenceNotEnabled): modelStatus.stringValue = "Apple Intelligence: Turn it on in System Settings, then check setup again."
        case .unavailable(.modelNotReady): modelStatus.stringValue = "Apple Intelligence: The on-device model is not ready yet. Allow its download to finish, then check again."
        default: modelStatus.stringValue = "Apple Intelligence: Unavailable. Check Apple Intelligence in System Settings."
        }
        SFSafariExtensionManager.getStateOfSafariExtension(withIdentifier: "dev.monroe.SafariOTPPrototype.Extension") { [weak self] state, _ in
            guard let self else { return }
            self.extensionStatus.stringValue = state.map { $0.isEnabled
                ? "Safari extension: Enabled. Website access is checked separately in Safari."
                : "Safari extension: Disabled. Enable it in Safari Extension Settings." }
                ?? "Safari extension: Unable to check. Open Safari Extension Settings to confirm."
        }
    }
    @objc private func settings() {
        SFSafariApplication.showPreferencesForExtension(withIdentifier: "dev.monroe.SafariOTPPrototype.Extension") { [weak self] error in
            self?.settingsStatus.stringValue = error == nil ? "Allow access to Google Messages only, then return here to check setup."
                : "Open Safari → Settings → Extensions and select Android OTP for Safari."
        }
    }
    @objc private func enableNotifications() {
        Task {
            await CopyNotifications.requestPermission()
            refreshReadiness()
        }
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner])
    }
    @objc private func openMessages() { NSWorkspace.shared.open(URL(string: "https://messages.google.com/web/")!) }
    @objc private func quitApp() { NSApp.terminate(nil) }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}
