# Security reporting

This is an early preview that reads Google Messages previews and can replace the system clipboard. There is no production support commitment or public signed installer yet. See [PRIVACY.md](PRIVACY.md) for data flow and [validation](docs/validation.md) for unverified scenarios.

For a suspected vulnerability, use GitHub's **Report a vulnerability** option in this repository's Security tab if private reporting is available. If it is unavailable, ask the maintainer for a private reporting channel without posting exploit details or sensitive data publicly. Do not put security-sensitive reports in public issues.

Describe the affected version/commit, impact, reproduction with fictional data, and the relevant trust boundary. Never send real messages, verification codes, account details, clipboard contents, credentials, signing identities, or unredacted logs/screenshots. Do not access another person's account or messages to demonstrate a problem.

Until a fix is available, the popup pause switch stops automatic copying; disabling the extension in Safari settings stops extension processing. Remove the containing app to uninstall. Report ordinary reliability problems through the bug template using metadata only.
