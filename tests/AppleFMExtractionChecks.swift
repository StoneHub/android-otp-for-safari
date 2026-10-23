import FoundationModels
import Foundation
@main struct AppleFMExtractionChecks {
 static func main() async {
   let fixtures = [
     ("simple", "Example login verification code: 824196.", "824196"),
     ("leading-zero", "Example login verification code: 004218.", "004218"),
     ("no-code", "Your sandwich order is ready for pickup.", ""),
     ("anti-scam-warning", "ExampleID: If someone asks for your code, STOP; it's a SCAM. We will never contact you for this code. Only enter it online at login. Your code is: 824196.", "824196")
   ]
   var failures = 0
   for (name, text, expected) in fixtures {
     do {
       let code = try await OTPExtractor().extract(from: text)
       let matched = code == expected
       print("\(matched ? "PASS" : "FAIL") \(name): exact fictional extraction=\(matched)")
       if !matched { failures += 1 }
     } catch {
       print("FAIL \(name): \(String(reflecting: type(of: error))) case=\(Mirror(reflecting:error).children.first?.label ?? "unknown")")
       failures += 1
     }
   }
   if failures > 0 { exit(1) }
 }
}
