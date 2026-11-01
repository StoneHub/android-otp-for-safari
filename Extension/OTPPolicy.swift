import Foundation

/// A conservative prerequisite for model extraction, never a regex extraction fallback.
enum OTPPolicy {
    // Keep in sync with the content-script prefilter. Bare “code” also describes ZIPs,
    // orders and coupons; uncertain previews must leave the clipboard alone.
    static func hasAuthenticationContext(_ text: String) -> Bool {
        guard text.range(of: #"^\s*you\s*:"#, options: [.regularExpression, .caseInsensitive]) == nil else { return false }
        if text.range(of: #"\b(?:login|log[ -]?in|sign[ -]?in|authenticate)\b"#, options: [.regularExpression, .caseInsensitive]) != nil,
           text.range(of: #"\b(?:code|pin|passcode)\b"#, options: [.regularExpression, .caseInsensitive]) != nil { return true }
        return text.range(of: #"\b(?:otp|2fa|two[ -]factor|one[ -]time(?:[ -](?:password|passcode|code))?|(?:verification|authentication|security|login|log[ -]?in|sign[ -]?in)\s+(?:code|pin|passcode)|(?:code|pin|passcode)\s+(?:for|to)\s+(?:your\s+)?(?:login|log[ -]?in|sign[ -]?in|verify|authenticate))\b"#,
                          options: [.regularExpression, .caseInsensitive]) != nil
    }

    static func permits(_ code: String, in text: String) -> Bool {
        guard hasAuthenticationContext(text),
              code.range(of: #"^[A-Za-z0-9]{4,10}$"#, options: .regularExpression) != nil,
              code.range(of: #"[0-9]"#, options: .regularExpression) != nil else { return false }
        let token = NSRegularExpression.escapedPattern(for: code)
        return text.range(of: "(?<![A-Za-z0-9])" + token + "(?![A-Za-z0-9])", options: .regularExpression) != nil
    }
}
