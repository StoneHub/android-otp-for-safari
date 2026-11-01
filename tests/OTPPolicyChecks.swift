import Foundation

@main struct OTPPolicyChecks {
    static func main() {
        let rejected = ["12345", "2025550123", "Billing ZIP code: 12345", "Verify your phone number: 2025550123",
                        "Order 123456 is ready", "Your pickup code is 123456", "Use coupon code SAVE20",
                        "Your code is 123456", "You: Your verification code is 123456"]
        for text in rejected {
            precondition(!OTPPolicy.hasAuthenticationContext(text), "Non-authentication preview reached extraction")
            precondition(!OTPPolicy.permits("123456", in: text))
        }
        for text in ["Verification code: 004218", "004218 is your one-time password", "Security code: 004218",
                     "Your OTP is 004218", "Code to sign in: 004218", "Sign-in code: 004218",
                     "Only enter it online at login. Your code is: 004218."] {
            precondition(OTPPolicy.permits("004218", in: text), "Authentication format rejected")
        }
        precondition(OTPPolicy.permits("A4B9Z2", in: "Login code: A4B9Z2"))
        precondition(!OTPPolicy.permits("4218", in: "Verification code: 004218"), "No partial tokens")
        precondition(!OTPPolicy.permits("004218", in: "Verification code: X004218Y"))
        precondition(!OTPPolicy.permits("123456", in: "Verification code: 004218"), "No invented codes")
        precondition(!OTPPolicy.permits("verification", in: "Verification code: 004218"))
        print("PASS authentication prerequisite, outgoing previews, exact complete tokens and code shape")
    }
}
