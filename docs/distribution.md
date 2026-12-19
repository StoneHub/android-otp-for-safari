# Local DMG packaging notes (historical)

> **Deprecated.** This prototype is deprecated in favor of [TailOps](https://github.com/StoneHub/tailops-monitor) and its Android companion work. Public DMG, notarized, and Mac App Store distribution were cancelled. The packaging and local-update scripts remain in the repository for reference only.

## Historical state

The packaging command builds an Apple silicon Release app, checks its website scope and fixture exclusion, and creates a read-only DMG with an Applications shortcut, install notes, and privacy details. It mounts the image without opening Finder, verifies the packaged app against the resolved current build, and ejects the image. A JSON receipt records the SHA-256, source commit, version, and validation state. No command here uploads, notarizes, installs, publishes, or changes browser permissions.

Local candidates built by this script were packaging review artifacts only, never public installers, and their receipts marked notarization, real-OTP acceptance, and distribution readiness false. Never instruct users to bypass Gatekeeper for an unsigned candidate.

Public Developer ID signing, notarization uploads, App Store submission, and public distribution were never carried out and are no longer planned.

## Local candidate

Requires Xcode, XcodeGen, Python 3, Node.js, and the existing source artwork. From the repo root:

```sh
python3 scripts/package-preview.py --mode candidate
```

The command runs the focused checks, resolves the Release product from that invocation's build settings, and leaves only the DMG and receipt in ignored `artifacts/`. Temporary products and mounted images are cleaned up. Existing candidates are not overwritten; choose an empty `--output-dir` to make another comparison. A dirty-source candidate is marked in its receipt. Build logs remain local in `evidence/` and may contain machine/signing metadata.

## Publisher signing

Apple documents [Developer ID signing and notarization for Safari web extensions outside the Mac App Store](https://developer.apple.com/documentation/safariservices/distributing-your-safari-web-extension). Source is licensed under [MIT](../LICENSE). No binary distribution route was finalized before deprecation.

An explicitly selected, valid Developer ID Application certificate and its matching team are required for this optional signing mode:

```sh
python3 scripts/package-preview.py --mode developer-id \
  --identity EXACT_CERTIFICATE_SHA1 --team PUBLISHER_TEAM_ID
```

This requires a clean working tree and refuses missing identities, Apple Development certificates, or a certificate/team mismatch. It never selects the first certificate or another publisher automatically. Both app and native extension must have the chosen Developer ID team, App Sandbox, hardened runtime, and no debugging entitlement. The resulting image is still a **signed candidate**, not notarized or approved for publication.

No project-specific Developer ID certificate was configured or used before this prototype was deprecated.

## Local development updates

Keep the existing signed development identity/team for the installed trial. Capture `xcodebuild -showBuildSettings -json` using the same arguments as the successful build, then pass that JSON to:

```sh
python3 scripts/install-preview.py --build-settings /path/to/current-build-settings.json
```

The helper resolves that product, refuses a running setup app, a different publisher team, or an unrelated destination app, validates signatures, stages the exact bytes, and verifies the installed bundle. It retains the old app until validation/registration succeeds and restores it on failure. It registers the installed extension and removes only that exact source build's registration. It does not enable the extension or grant website access. After opening setup, reload Google Messages so the new listener takes over.

Preview 0.0.4 migrates the earlier `Safari OTP Prototype.app` installation to `Android OTP for Safari.app` using the same bundle identifiers and signing team. The updater keeps one installed copy and restores the earlier name if replacement fails. If both names already exist, it stops for inspection rather than choosing or deleting a copy.

This script was for local development only. Automatic updates were never implemented, and no end-user DMG will be published.

## Unmet release gates (cancelled)

Because this prototype was deprecated before public distribution, real-OTP acceptance, long-idle/sleep validation, clean-Mac install checks, publisher signing, notarization, and App Store submission were not completed.
