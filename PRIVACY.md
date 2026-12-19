# Android OTP for Safari prototype privacy (historical)

**Deprecated.** This repository is deprecated in favor of [TailOps](https://github.com/StoneHub/tailops-monitor) and its Android companion work. This document is kept for reference and describes the archived prototype, not a released product.

## Data flow

Android OTP for Safari requests website access only to Google Messages at `messages.google.com`. It watches preview text in the signed-in conversation list. Existing previews are baselined on load. Candidate text is sent in memory through the bundled native extension to Apple's on-device Foundation Model. A validated code is copied to the system clipboard.

There is no cloud model fallback, analytics SDK, message-sending feature, or separate local server in this prototype. Google Messages itself remains an online Google service.

## Retained data

The extension saves operational metadata: model/connection state, pause preference, listener counters and last-update time, latest result state, result time, source, code length, latency, and whether the tab was hidden and setup app closed. It does not intentionally store message text, senders, or copied codes in logs, browser storage, files, or model chat history. Temporary preview fingerprints are kept in memory for deduplication.

## Copy notifications

If notifications are authorized in macOS, the native extension schedules “Code copied to clipboard” only after a successful clipboard write. Alerts contain no code, message, sender, or account information. The setup app requests alert permission only when Enable Copy Notifications is selected. Permission and delivered-alert counts are exposed as diagnostic metadata; no push server or remote notification service is used. macOS Focus and notification preferences can affect presentation.

## Clipboard and controls

Automatic copying replaces existing clipboard contents. Clipboard managers, other apps, and Universal Clipboard may access or retain them independently. Android OTP for Safari does not clear copied codes automatically.

The popup switch pauses copying and persists that preference. Pausing also invalidates an in-flight result before its clipboard write. Keep Safari and the Messages conversation list open when enabled; the setup app can be quit. Disable the extension in Safari settings to stop it, or remove the containing app to uninstall. Browser-managed extension metadata may remain until Safari removes it.

## Development tests

Only Debug builds include the fictional test page. It replaces the clipboard when run and labels its receipt as a development test. Release builds exclude that page and its script and reject the synthetic native source. Never submit real messages or codes in issue reports; use only status metadata and fictional examples.

Real-message accuracy, long-idle delivery, sleep/wake behavior, and clean-Mac distribution were not validated before development stopped.
