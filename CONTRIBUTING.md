# Contributing and dogfooding

Android OTP for Safari is an early local preview. Start with the [README](README.md), [privacy notes](PRIVACY.md), and [validation record](docs/validation.md). Source availability does not mean a signed public installer is available or real-message reliability is established.

## Fast feedback loop

1. Check existing [issues](https://github.com/StoneHub/android-otp-for-safari/issues) before opening another report. Real-message acceptance is tracked in [#1](https://github.com/StoneHub/android-otp-for-safari/issues/1) and binary distribution preparation in [#2](https://github.com/StoneHub/android-otp-for-safari/issues/2); use those threads rather than opening duplicates.
2. Make a small change using fictional fixtures. Keep website access limited to Google Messages and preserve pause, freshness, and exact-source validation.
3. Run `sh scripts/check.sh` from the repository root. This checks JavaScript syntax, browser message boundaries, metadata-only storage, installer recovery, and native clipboard policy with a fake writer. It requires Node.js, Python 3, and Xcode command-line tools. It does not read messages or write the clipboard.
4. For extraction changes, optionally run `sh scripts/check-model.sh` with Apple Intelligence ready. It uses fictional inputs and the actual local model without writing the clipboard. Follow [validation](docs/validation.md) for behavior-specific acceptance.
5. For app or extension changes, build the affected configuration using the README. Install through the existing [local development updater](docs/distribution.md#local-development-updates), using build settings from that exact build. Reload Messages afterward. A build alone does not establish the installed or running behavior.
6. Report the commit/version, checks performed, remaining uncertainty, and a short “test when you sit down” list in the issue or pull request. Distinguish synthetic tests from naturally arriving messages.

Documentation-only changes need link/wording review; they do not require rebuilding the app. Use the affected build and meaningful behavioral checks for code changes; broaden checks when failures or affected boundaries warrant it. Keep any GitHub Actions manual-only while this remains a solo dogfood project.

## Safe reports

Use status metadata and fictional examples only. Useful fields include app version, macOS/Safari version, Apple Intelligence readiness, listener state, source, result/error state, code length, latency, background-tab status, and whether setup was closed. Say only whether a privately checked clipboard match succeeded.

Never attach real codes, message text, senders, phone numbers, account details, clipboard contents, credentials, signing identities, or screenshots of conversations. Local `evidence/` and packaging/build outputs stay out of commits. Review logs and diffs before posting; ignored files are not automatically safe to share.

Debug synthetic tests intentionally replace the clipboard with a fictional code. Run them only when ready for that replacement. Do not trigger texts, send messages, change account/browser permissions, or publish builds as part of a bug report.

For suspected vulnerabilities, follow [SECURITY.md](SECURITY.md). Signed/notarized distribution and public binaries remain on hold pending the existing release gates; see [distribution](docs/distribution.md).
