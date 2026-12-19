# Android OTP for Safari

> **Deprecated.** This Safari extension prototype is deprecated and no longer under active development. It has been superseded by [TailOps](https://github.com/StoneHub/tailops-monitor) and its Android companion work. No signed installer, DMG release, or App Store distribution is planned. The MIT-licensed source remains here for reference.

An archived macOS Safari extension prototype that watches new Google Messages previews, asks Apple's on-device Foundation Model to extract a verification code, and copies the validated result to your clipboard.

<img src="assets/brand/icon-master.png" alt="Draft Android OTP for Safari icon" width="160">

**Final prototype status (0.0.7).** Synthetic background-tab tests passed while the setup app was closed. Real incoming Google Messages OTP delivery, long-idle behavior, and sleep recovery were never verified before development stopped. Local DMG packaging scripts were prototyped, but no signed or notarized public download was released.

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

Google Messages DOM changes and Safari suspension can cause missed or mistaken events. Model errors and incorrect classifications remain possible. See the [historical validation record](docs/validation.md) for what was and was not verified.

Preview 0.0.6 added scans when the page regains focus/visibility, returns from the back/forward cache, or its scheduled heartbeat runs. It retries listener status every 15 seconds while Safari schedules the page. This does **not** keep a sleeping tab awake. After a gap of 90 seconds or more, current previews are baselined rather than copied because their age is unknown. Pause/resume also baselines current previews. The popup flags missing check-ins so you can visit Messages to resume; real idle/sleep acceptance was never completed.

Related projects: [TailOps](https://github.com/StoneHub/tailops-monitor) (replacement workflow), [Apple FM Swift](https://github.com/StoneHub/apple-fm-swift), [Apple FM Terminal](https://github.com/StoneHub/apple-fm-terminal), and [Safari Agent](https://github.com/StoneHub/safari-agent).

## Historical project notes

- [Privacy details](PRIVACY.md)
- [Validation record](docs/validation.md)
- [Installation, removal, and troubleshooting](docs/install.md)
- [Local DMG packaging notes](docs/distribution.md)
- [Development story draft](docs/story.md)
- [Draft icon, promo art, and listing copy](docs/marketing.md)
- [Safari MCP findings](docs/safari-mcp.md)

The product name and art were drafts. This project is not affiliated with Apple or Google. Source remains available under the [MIT License](LICENSE). No signed/notarized public installer or App Store release is planned.

## Local checks (reference)

This repository is deprecated and no longer accepts contributions or dogfood reports; see [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md). The existing local test scripts remain runnable against the archived source:

Run `sh scripts/check.sh` for JavaScript syntax, browser-message trust/pause/storage checks, and native clipboard-policy checks. These tests use fictional data and a fake clipboard writer. They do not establish real-message detection.

To inspect a Release build, build the Release configuration separately and run `python3 scripts/check-release.py /path/to/the/resolved-built.app` to verify fixture exclusion in that product. Keep build products out of Git and supply personal signing identities locally.

For the optional live Apple FM regression check, run `sh scripts/check-model.sh` on a supported Mac with the local model ready. It uses fictional authentication, confusing-number, ambiguous-code, and prompt-like cases, prints only pass/fail metadata, and never reads messages or writes the clipboard.
