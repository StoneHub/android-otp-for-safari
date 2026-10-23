import Foundation

@main
struct ClipboardGateChecks {
    static func main() async {
        await MainActor.run {
            let suite = "dev.safari-otp.tests." + UUID().uuidString
            let defaults = UserDefaults(suiteName: suite)!
            defer { defaults.removePersistentDomain(forName: suite) }
            var clock = Date(timeIntervalSince1970: 1000)
            var writes = [String]()
            let gate = ClipboardGate(defaults: defaults, now: { clock }, write: { writes.append($0); return true })
            let deadline = 1_020_000.0
            assert(gate.enabled)
            assert(gate.begin(id: "in-flight", deadline: deadline))
            gate.setEnabled(false)
            assert(gate.copy("004218", id: "in-flight", deadline: deadline) == "paused")
            assert(writes.isEmpty, "pause must block an already generated result")
            let reopened = ClipboardGate(defaults: defaults, write: { _ in fatalError("paused write") })
            assert(!reopened.enabled, "pause survives worker recreation")
            gate.setEnabled(true)
            assert(gate.copy("004218", id: "in-flight", deadline: deadline) == "stale-result")
            assert(gate.begin(id: "older", deadline: deadline))
            assert(gate.begin(id: "newer", deadline: deadline))
            assert(gate.copy("004218", id: "older", deadline: deadline) == "stale-result")
            assert(gate.copy("004218", id: "newer", deadline: deadline) == "copied")
            assert(writes == ["004218"], "leading zeros preserved")
            clock = Date(timeIntervalSince1970: 1021)
            assert(gate.copy("123456", id: "newer", deadline: deadline) == "stale-result")
            assert(!gate.begin(id: "expired", deadline: deadline))
            assert(writes == ["004218"], "expired requests cannot overwrite clipboard")
            assert(defaults.dictionaryRepresentation()["automaticCopyEnabled"] as? Bool == true)
            print("PASS clipboard pause persistence, in-flight invalidation, request ordering, deadline, leading zeros")
        }
    }
}
