# Contributing (deprecated)

**This repository is deprecated.** Android OTP for Safari has been superseded by [TailOps](https://github.com/StoneHub/tailops-monitor) and its Android companion work. No new features, bug fixes, dogfood reports, or public binary releases are planned.

The MIT-licensed source remains available for reference. If you inspect or modify a local copy:

1. Run `sh scripts/check.sh` from the repository root to verify JavaScript syntax, browser message boundaries, metadata-only storage, installer recovery, and native clipboard policy with a fake writer. It requires Node.js, Python 3, and Xcode command-line tools, and does not read messages or write the clipboard.
2. Optionally run `sh scripts/check-model.sh` on a supported Mac with Apple Intelligence ready to run fictional extraction cases against the local model without writing the clipboard.
3. Keep real codes, message text, senders, phone numbers, account details, clipboard contents, credentials, signing identities, and screenshots out of any fork or report.

See [README.md](README.md), [PRIVACY.md](PRIVACY.md), [SECURITY.md](SECURITY.md), and the [historical validation record](docs/validation.md) for context.
