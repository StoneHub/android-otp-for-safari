import AppKit

/// Checks request freshness and pause state in the same actor as the clipboard write.
@MainActor
final class ClipboardGate {
    static let shared = ClipboardGate()
    private let defaults: UserDefaults
    private let now: () -> Date
    private let write: (String) -> Bool
    private var latestID = ""
    private let enabledKey = "automaticCopyEnabled"

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init,
         write: @escaping (String) -> Bool = { code in
             NSPasteboard.general.clearContents()
             return NSPasteboard.general.setString(code, forType: .string)
         }) {
        self.defaults = defaults
        self.now = now
        self.write = write
    }

    var enabled: Bool { defaults.object(forKey: enabledKey) as? Bool ?? true }

    func setEnabled(_ enabled: Bool) {
        defaults.set(enabled, forKey: enabledKey)
        latestID = ""
    }

    func begin(id: String, deadline: Double) -> Bool {
        guard enabled, deadline > now().timeIntervalSince1970 * 1000 else { return false }
        latestID = id
        return true
    }

    func copy(_ code: String, id: String, deadline: Double) -> String {
        guard enabled else { return "paused" }
        guard latestID == id, deadline > now().timeIntervalSince1970 * 1000 else { return "stale-result" }
        return write(code) ? "copied" : "clipboard-failed"
    }
}
