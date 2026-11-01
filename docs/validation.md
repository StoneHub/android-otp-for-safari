# Validation and release work

## Established on October 17, 2026

- Built and development-signed with Xcode 27 on macOS 27.2.
- Installed app matched all 18 files in the resolved build; strict signature verification passed. The launched process path was verified inside the installed app.
- Safari extension enabled with user consent on Google Messages only. The signed-in conversation-list listener reported armed with 50 preview elements; initial messages were baselined.
- A synthetic fixture reached the actual on-device Apple Foundation Model from a hidden tab with the setup app closed. Receipt: `source: synthetic-fixture`, `state: copied`, `backgroundTab: true`, `setupAppRunning: false`, `codeLength: 6`, `latencyMS: 819`.
- An independent clipboard comparison confirmed the fictional code without printing it. Text/code contents are excluded from retained receipts.

The initial repository project was regenerated without a personal development team and an unsigned Debug build succeeded. JavaScript syntax, documentation links, and the staged text privacy scan passed at that checkpoint.

This applies to the original installed prototype. New artwork is a draft asset, not the installed app icon. Machine-specific receipts and signing details stay local, outside shared history.

## Preview 0.0.2 preparation

The installed preview adds readable model/listener/result status, a persisted pause switch, setup instructions, and draft privacy documentation. Native pause and freshness checks now run in the same main-actor operation as the clipboard write, so a paused, superseded, or expired model result cannot write afterward.

Focused browser-message tests passed for source restrictions, invalid payloads, pause behavior, metadata-only storage, and the Debug/Release fixture boundary. Native policy checks passed for pause persistence, in-flight invalidation, superseded results, deadlines, and preserving leading zeros, using an isolated preference suite and fake writer.

Signed Debug and unsigned Release builds passed. The installed app's 20 files matched the resolved Debug product, strict signature verification passed, and the launched setup process path was verified. Safari's popup showed the native model available; pause, popup reopen with pause retained, and resume were verified. The setup app was then quit.

A fresh fictional background test again reached the actual Apple Foundation Model with the setup app closed: `source: synthetic-fixture`, `state: copied`, `backgroundTab: true`, `setupAppRunning: false`, `codeLength: 6`, `latencyMS: 752`, at `2026-10-17T21:45:36Z`. A separate clipboard comparison passed without printing the code. The subsequent popup-only test-launcher change does not change that extraction path.

The Release product was inspected directly: `fixture.html` and `fixture.js` were absent, the generated development flag was false, and the native binary excluded the synthetic-source literal. The popup labels synthetic results as development tests. Artwork remains draft-only.

During local updates, Safari registered both the build product and installed extension; removing the task-owned build registration restored the installed popup. Future update tooling must avoid duplicate registrations. The development launcher did not open a tab through Computer Use; the successful trial used its visible extension URL manually. The launcher was simplified to a normal link, but activation through Computer Use still did not open it. Verify that development-only interaction manually before relying on it; it is excluded from the public workflow. No broader tab permission was added.

After the update the signed-in Messages conversation list was refreshed without exposing conversation contents. Its metadata reported armed, 50 preview elements, zero changes/candidates, copying enabled, model available, and setup app closed. The test tab was closed and Messages left in the background.

Public distribution is still pending real-message acceptance, broader reliability checks, final product/license decisions, and a verified signed/notarized or App Store package. No public release or notarization upload occurred.

## Preview 0.0.3 install preparation — October 18

The setup app now displays the existing original icon, checks on-device model readiness, and queries Safari's extension enabled state. It explains that website access is a separate permission, warns about running outside Applications, and explains reloading Messages after an update. Readiness checks do not generate model output or read messages.

The signed local Debug build passed. The new installation helper resolved the product from the matching current build settings, copied it to Applications, and verified all 21 bundle files and the strict signature. The launched executable path was verified inside that installed app. Computer Use and a screenshot confirmed the icon, Applications location, model ready, extension enabled, and setup controls fitting the window. The existing extraction, popup, and clipboard policy source are unchanged from 0.0.2; the October 17 live-model fixture remains the latest model-to-clipboard evidence.

Eight focused Python checks passed for explicit publisher identity/team selection and local install recovery, alongside the existing browser-message and native clipboard-policy checks. Install checks exercised preserving unrelated files/apps and restoring the previous app after a post-install failure. The helper also removes the exact build product's extension registration; it does not alter Safari website permission or choose a new signing team.

The new packaging command built an arm64 Release app, checked bundle/extension/browser versions, Google Messages-only scope, icon, executables and fixture exclusion, created a read-only DMG, mounted it without Finder, and verified the packaged app against the current build before ejecting. The JSON receipt includes source commit, checksum and explicit false readiness/notarization/live-OTP flags. The locally tested candidate is unsigned and is retained for packaging review only.

Monroe explicitly chose to keep development mode while resolving the publisher account. Developer ID signing, notarization uploads, App Store submission, and public distribution are on hold. The only available Developer ID certificate has a different publisher name; it was not selected. Developer ID signing, notarization and clean-Mac/Gatekeeper acceptance have not been performed. No account, certificate, browser-access setting, or public release was changed. [Packaging and distribution steps](distribution.md) describe the prepared future workflow.

This slice does not establish real OTP delivery, model behavior on another Mac, sleep/idle reliability, or a public-ready installer. Reload the existing signed-in Google Messages conversation list after this update; check the popup before the next naturally arriving OTP.

## Preview 0.0.4 name update — October 18

The selected working name, **Android OTP for Safari**, now appears in the app bundle/display name, setup heading and window, Safari extension metadata and toolbar title, popup heading, and development fixture. The generated project, install instructions, privacy draft, and packaging names match. Internal bundle identifiers remain unchanged so this continues as the same Safari extension.

The signed Debug product was resolved from the matching build settings and installed as `Android OTP for Safari.app`. All 21 installed files match the checked build; strict signature and actual installed executable-path checks passed. The previous `Safari OTP Prototype.app` copy is absent. Safari has one registered extension, version 0.0.4, at the new installed path. Computer Use confirmed the setup heading fits, Apple Intelligence is ready, and Safari Settings and the toolbar display the new name with the extension enabled. The popup's renamed source is present in the installed bundle; the live popover layout was not rechecked during this slice.

Ten focused Python checks passed, including successful app-name migration and restoration of the previous name/content after registration failure, alongside the existing browser-message and native clipboard-policy checks. An unsigned Release build also passed the product checks for versions, website scope, executables, icon and development-fixture exclusion. This slice did not rebuild the DMG or change extraction/clipboard behavior.

The setup app was closed after verification. Reload Google Messages after the update. No new message/model/clipboard trial occurred; real OTP, idle/sleep and public distribution acceptance remain pending. Development signing remains in place while the publisher account is resolved.

## Preview 0.0.5 missed-code fix and copy notifications — October 18

A real-arrival trial did not copy. The listener had seen two candidate changes and the latest native receipt was `FoundationModels.LanguageModelError`, `guardrailViolation`, with setup closed. No real message, code, sender, or account data was saved. This establishes a failed extraction attempt, not successful real-message acceptance.

The unchanged model call was isolated behind `OTPExtractor`. A fictional simple-code case passed while a fictional anti-scam-warning case reproduced the guardrail failure. Apple documents [content-transformation guardrails](https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel/guardrails/permissivecontenttransformations) for sensitive source text with String generation; guided generation still uses the default guardrails. The extractor now uses that supported String transformation mode. Clipboard writes still require the exact source substring, ASCII code shape, a digit, current request/deadline, and copying enabled. There is no regex extraction fallback. Refusal/prose output cannot pass the code validation.

The optional live check, `sh scripts/check-model.sh`, exercises the actual extraction seam using fictional text only and never writes the clipboard. Simple code, leading-zero, no-code and anti-scam-warning cases passed after the change. The focused Python/browser/native policy suite also passed, and Debug and unsigned Release builds passed the Release scope/fixture checks. Declared fixture build inputs address a signing dependency exposed during the update; the installer rejected the invalid incremental bundle before any replacement, and the subsequent clean and final incremental installs passed strict signature checks.

Copy notifications use the native User Notifications framework with alert permission requested from setup. Only a successful clipboard write schedules “Code copied to clipboard”; alert content contains no code, text, sender, or account. The popup exposes permission and delivered-copy-notification counts, and explains model guardrail refusals directly. macOS reported alerts enabled and one delivered copy notification. Synthetic native receipts reported `copied`, `notification: scheduled`, and setup closed. The latest retained UI receipt was a foreground synthetic event, so it is not new background-acceptance evidence. An independent comparison observed a new fictional clipboard write and restored the preceding clipboard privately from memory.

The installed development preview is 0.0.5. After updating, the signed-in Google Messages tab was reloaded. Readback showed `armed`, 50 initial previews baselined, zero new changes/candidates, native model available, automatic copying enabled, notifications enabled, and setup closed. The temporary test/status tabs were closed; Messages remains in the background. The next naturally arriving OTP is still needed to establish real-message success after this fix. Public signing/distribution remains on hold.

## Preview 0.0.6 listener recovery — October 23

The previous content listener observed DOM mutations, but visibility changes only sent status. It had no scheduled reconciliation or stale-listener indication. A background page that Safari suspends cannot run those callbacks; this fix does not claim to prevent suspension or establish why any individual real message was missed.

The listener now reconciles on visibility, focus, and back/forward-cache restoration and sends a heartbeat every 15 seconds while scheduled. It observes the document root so replacing the page body does not detach observation. After a scan gap of 90 seconds or more, existing previews are rebaselined rather than submitted for extraction; restored cached pages and pause/resume also baseline current previews. This deliberately avoids copying expired or paused-period codes on return. A fresh subsequent eligible change follows the existing Apple FM path. No broader website scope, server, keepalive service, cloud inference, or extraction fallback was added.

Synthetic content-script tests cover initial suppression, ordinary changes, a short-gap wake before a mutation callback, duplicate suppression, a long-gap wake without replay followed by a fresh message, pause/resume with deferred mutations, cached-page restoration, heartbeat reporting, and root observation. The focused Python/browser/native policy checks also passed. These use fictional text and a fake extension transport; no model or clipboard call occurs in these content tests.

The signed Debug preview 0.0.6 (build 6) was built from source revision `d31f30d`, resolved from the matching build settings, and installed over the existing development preview. All 21 bundle files matched, strict signature verification passed, and the launched executable path was verified inside the installed app. The setup app launched only for this check was then closed, and disposable build output was removed. The signed-in Messages tab still needs a reload to use the updated content script.

Real-page recovery, natural-message success and actual sleep/idle behavior are **not yet established**. The popup distinguishes recent listener activity from a missing check-in; recent metadata alone does not prove delivery or an active phone connection.

Test when you sit down: check preview version and listener timestamp; let Messages sit in the background, then visit it and confirm check-ins resume. After a long suspension, an already visible old preview must not overwrite the clipboard. The next naturally arriving eligible message still needs a private match and `google-messages` receipt. Record counters/result metadata only in [issue #1](https://github.com/StoneHub/android-otp-for-safari/issues/1).

## Preview 0.0.7 conservative OTP detection — November 1

A reported false-copy notification during an ordinary number exchange exposed a permissive prerequisite: any short alphanumeric token plus any digit could reach Apple FM, and exact-substring validation did not establish authentication purpose. No private message, sender, screenshot or clipboard data is retained in this record.

The browser now requires explicit authentication wording and a candidate token containing a digit. The native extractor independently checks authentication context and rejects previews beginning with “You:”. The model instruction requires a single explicitly identified authentication code and rejects ordinary numbers, pickup codes, coupons, and ambiguity. Final validation requires the complete literal source token, preventing partial-token copies. Pause, deadlines, lifecycle rebaselines, website scope and code-free notifications use the existing paths.

This deliberately favors precision: generic “your code” text without authentication context is skipped, and the current English prefilter can miss other languages. It does not establish message direction from Google's DOM when the preview omits its outgoing prefix. It still observes conversation-list previews, not full conversations.

Focused checks passed: browser source/pause/storage/lifecycle tests, ten packaging/install recovery tests, fake-clipboard freshness checks, native authentication/token policy, and all 17 fictional extraction cases against the actual on-device Apple model. Cases cover bare ZIP/phone numbers, billing ZIP verification, order/pickup/coupon numbers, ambiguous and outgoing previews, leading zeros, alphanumeric OTPs, mixed numbers, multiple codes, prompt-like text and anti-scam wording. The model check required access outside the command sandbox to reach Apple's local model service. Synthetic tests do not establish natural-message correctness or idle/sleep delivery.

Signed Debug 0.0.7 (build 7) was installed with the existing development identity. All 21 bundle files matched the resolved current Debug product, strict signature verification passed, executable hashes matched, and the running path was verified inside the installed app. The setup instance launched for proof was closed. The unsigned Release build passed website scope, version and fixture-exclusion checks. Reload Messages to activate the new content script; no real-message or clipboard trial was performed.

Task owner: OTP filtering follow-up. Disposable `.build/otp-filter` output and its exact build-product extension registrations were removed after installation and Release verification. Compact local build/settings/install receipts remain under ignored `evidence/otp-filter-20261101` for development verification; remove when superseded. No task-owned background process remains.

Test when you sit down: reload Messages after updating; ordinary ZIP/phone/order replies should leave the clipboard alone; the next naturally arriving explicitly labeled OTP should copy privately with a `google-messages` receipt. Also retain the background/sleep acceptance in issue #1. No real message should be triggered solely for testing.

## Next acceptance: a real message

Owner: Monroe for the next naturally arriving OTP; development follow-up in this repository.

Keep Safari and the signed-in Google Messages conversation list open, another tab in front, and the setup app closed. After the next OTP, paste privately and check the popup. Success requires a `google-messages` receipt, a clipboard match, and background/app-closed metadata. Record only success/failure and metadata, never the real code, message, sender, or account.

If it fails, inspect listener/model state and whether Messages itself received the preview. Selector compatibility, unread markers, and Safari suspension are separate possibilities.

## Before broader distribution

- Validate real arrival, repeated/simultaneous messages, slow responses, history insertion, long idle, sleep/wake, and model unavailability.
- Test confusing numbers and prompt-like text. Exact substring validation alone does not establish correct classification.
- Review native-message trust boundaries, deadline/clipboard races, deduplication collisions, false-copy behavior, and clipboard privacy. Design pause controls and explain automatic clipboard replacement.
- Confirm website scope, disable/uninstall behavior, supported hardware/OS, and clean-machine install/update.
- Keep the verified Release fixture exclusion intact when packaging a distributable.
- Source is now licensed under [MIT](../LICENSE). Confirm the name and review art, license notices, and third-party notices. Publish accurate privacy/support information.
- Choose distribution, complete signing/notarization or App Store requirements, test the exact distributable, and obtain public-release approval.

## Output ownership

The canonical checkout and draft assets remain for development. The installed prototype remains for Monroe's live-text trial. Local `evidence/` retains original build/runtime receipts. Disposable task build outputs are removed after verification. No task-owned server, daemon, or launch agent remains.

The latest local DMG candidate and checksum receipt in ignored `artifacts/` are retained for Monroe's packaging review. This task owns them; remove superseded candidates after a replacement is verified. Temporary packaging mounts, intermediate builds, and validation copies are cleaned up. They are not a public download.
