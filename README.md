# Android OTP for Safari

Canonical source and dogfood feedback: [StoneHub/android-otp-for-safari](https://github.com/StoneHub/android-otp-for-safari).

An early macOS Safari extension that watches new Google Messages previews, asks Apple's on-device Foundation Model to extract a verification code, and copies the validated result to your clipboard.

<img src="assets/brand/icon-master.png" alt="Draft Android OTP for Safari icon" width="160">

**Early preview.** Synthetic background-tab tests passed while the setup app was closed. A real incoming Google Messages OTP, long-idle behavior, and sleep recovery remain unverified. Local DMG packaging candidates can be built; a signed/notarized public download is still pending.

## How it works

1. Keep a signed-in Google Messages for Web tab open in Safari.
2. The content script baselines existing previews and watches for changes.
3. Only previews with explicit authentication wording and a possible code pass through Safari native messaging to the bundled Swift extension. Bare numbers, generic “your code” messages, and previews beginning with “You:” are skipped.
4. Apple FM selects a single clearly identified authentication code using Apple’s supported content-transformation mode. Swift rechecks authentication context and accepts only a complete source token with 4–10 ASCII letters/digits and at least one digit, then writes it to the clipboard.
5. Paste wherever you need the code.

Enable Copy Notifications in setup to receive a code-free “Code copied to clipboard” alert after a successful write. macOS controls whether banners appear; the popup reports permission and delivery metadata.

The setup app can be quit after setup. Safari must remain running with the Messages tab open. There is no separately configured native messaging host, localhost server, login item, or cloud model fallback.

## Build and try

Requirements: an Apple Intelligence capable Mac, macOS 26 or later, Apple Intelligence enabled and model available, Xcode with the macOS 26 SDK or newer, XcodeGen, and your own development signing identity. The current checkpoint used Xcode 27 on macOS 27.2; the minimum deployment target has not been device-tested.

```sh
xcodegen generate
xcodebuild -project SafariOTPPrototype.xcodeproj \
  -scheme SafariOTPPrototype -configuration Debug \
  -derivedDataPath .build DEVELOPMENT_TEAM=YOUR_TEAM_ID build
```

Install the resulting `Android OTP for Safari.app` from `.build/Build/Products/Debug/`, then open it. Use its button to open Safari Extension Settings, enable **Android OTP for Safari**, and allow access to **messages.google.com only**. Sign in to Google Messages for Web yourself. You may need Safari's developer option to allow locally built extensions.

Setup now checks Apple Intelligence availability and Safari's extension enabled state, displays the app icon, and warns when running outside Applications. Website access is managed separately in Safari; an enabled extension alone does not establish Google Messages permission.

The toolbar popup shows model availability, the last listener update, and the latest result. Use **Automatically copy new codes** to pause or resume. Pause persists across restarts and prevents an in-flight result from writing after it finishes. Paused previews are not replayed on resume. Diagnostic metadata is available in a disclosure panel.

Debug builds include a synthetic test that intentionally replaces your clipboard with a fictional code. Put its tab in the background before the fixture fires and quit the setup app. Release builds omit the test page and disable the synthetic native source.

For a real-text trial, leave Messages on its conversation list in a background tab. After a new verification message arrives, paste into a suitable private field and check the popup for `source: google-messages` and `state: copied`. Keep actual codes and message contents out of bug reports.

Disable the extension in Safari settings to stop processing. Remove the containing app to uninstall; Safari manages the bundled extension. The prototype has no persistent helper service.

## Privacy and limitations

Candidate preview text travels in memory to the bundled native extension and Apple's local model. The extension does not intentionally persist or log message text or codes. Persisted status contains counts, timestamps, source, latency, model/error state, code length, and listener metadata. Preview fingerprints are retained temporarily in memory for deduplication. Google Messages itself still uses Google's service.

Copying replaces the current clipboard. Other apps can read the normal system clipboard, and it may participate in Universal Clipboard or clipboard history. The prototype does not expire or clear copied codes.

Preview 0.0.7 requires explicit authentication wording before extraction. The current prefilter recognizes English authentication phrases; terse or other-language OTP messages can be skipped. ZIPs, phone numbers, order references, pickup codes, coupons, and ambiguous numbers must leave the clipboard alone.

Google Messages DOM changes and Safari suspension can cause missed or mistaken events. Model errors and incorrect classifications remain possible. Read [validation and next steps](docs/validation.md) before relying on it.

Preview 0.0.6 adds scans when the page regains focus/visibility, returns from the back/forward cache, or its scheduled heartbeat runs. It retries listener status every 15 seconds while Safari schedules the page. This does **not** keep a sleeping tab awake. After a gap of 90 seconds or more, current previews are baselined rather than copied because their age is unknown. Pause/resume also baselines current previews. The popup flags missing check-ins so you can visit Messages to resume; real idle/sleep acceptance remains open.

Related on-device tools: [Apple FM Swift](https://github.com/StoneHub/apple-fm-swift), [Apple FM Terminal](https://github.com/StoneHub/apple-fm-terminal), and [Safari Agent](https://github.com/StoneHub/safari-agent). OTP stays independently usable and does not require these clients or MCP.

## Project notes

- [Privacy details](PRIVACY.md)
- [Installation, updates, removal, and troubleshooting](docs/install.md)
- [Build and inspect a local DMG candidate](docs/distribution.md)
- [Why I built it and the development journey](docs/story.md)
- [Draft icon, promo art, and listing copy](docs/marketing.md)
- [Safari MCP findings](docs/safari-mcp.md)

The product name and art are drafts. This project is not affiliated with Apple or Google. Source is available under the [MIT License](LICENSE). The project's signed/notarized public installer and App Store distribution remain on hold; source licensing does not establish binary readiness or lift the publisher/signing gates.

## Development checks

For a quick dogfood cycle: change a fictional fixture or a focused behavior, run `sh scripts/check.sh`, build the affected app/extension, update through the [local development updater](docs/distribution.md#local-development-updates), and reload Messages. Keep status-only feedback in the existing issue, including the version/commit and a short next-use test. See [CONTRIBUTING.md](CONTRIBUTING.md) for the complete loop and safe bug-report fields, and [SECURITY.md](SECURITY.md) for vulnerability reporting. Documentation-only changes do not require an app rebuild.

Run `sh scripts/check.sh` for JavaScript syntax, browser-message trust/pause/storage checks, and native clipboard-policy checks. These tests use fictional data and a fake clipboard writer. They do not establish real-message detection.

Build the Release configuration separately, then run `python3 scripts/check-release.py /path/to/the/resolved-built.app` to verify fixture exclusion in that actual product. Local compilation or development signing is not a notarized public installer. Keep build products out of Git; supply personal signing identities locally.

For the optional live Apple FM regression check, run `sh scripts/check-model.sh` on a supported Mac with the local model ready. It uses fictional authentication, confusing-number, ambiguous-code, and prompt-like cases, prints only pass/fail metadata, and never reads messages or writes the clipboard.
