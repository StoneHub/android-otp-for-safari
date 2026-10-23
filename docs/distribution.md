# Preparing an installable Android OTP for Safari download

## Current state

The packaging command builds an Apple silicon Release app, checks its website scope and fixture exclusion, and creates a read-only DMG with an Applications shortcut, install notes, and privacy details. It mounts the image without opening Finder, verifies the packaged app against the resolved current build, and ejects the image. A JSON receipt records the SHA-256, source commit, version, and validation state. No command here uploads, notarizes, installs, publishes, or changes browser permissions.

The current candidate is a local packaging review artifact. It is not a public installer, and its receipt explicitly marks notarization, real-OTP acceptance, and distribution readiness false. Never instruct users to bypass Gatekeeper for it.

Current direction, October 18: keep development mode while the publisher account is being resolved. Developer ID signing, notarization uploads, App Store submission, and public distribution remain on hold. The optional signing mode below is prepared tooling for a later explicitly authorized step; an available certificate does not lift this hold.

## Local candidate

Requires Xcode, XcodeGen, Python 3, Node.js, and the existing source artwork. From the repo root:

```sh
python3 scripts/package-preview.py --mode candidate
```

The command runs the focused checks, resolves the Release product from that invocation's build settings, and leaves only the DMG and receipt in ignored `artifacts/`. Temporary products and mounted images are cleaned up. Existing candidates are not overwritten; choose an empty `--output-dir` to make another comparison. A dirty-source candidate is marked in its receipt. Build logs remain local in `evidence/` and may contain machine/signing metadata.

## Publisher signing

Apple documents [Developer ID signing and notarization for Safari web extensions outside the Mac App Store](https://developer.apple.com/documentation/safariservices/distributing-your-safari-web-extension). Mac App Store distribution is another possible route. Source is licensed under [MIT](../LICENSE). The final binary distribution route, publisher identity, and name remain product decisions before release.

An explicitly selected, valid Developer ID Application certificate and its matching team are required for this optional signing mode:

```sh
python3 scripts/package-preview.py --mode developer-id \
  --identity EXACT_CERTIFICATE_SHA1 --team PUBLISHER_TEAM_ID
```

This requires a clean working tree and refuses missing identities, Apple Development certificates, or a certificate/team mismatch. It never selects the first certificate or another publisher automatically. Both app and native extension must have the chosen Developer ID team, App Sandbox, hardened runtime, and no debugging entitlement. The resulting image is still a **signed candidate**, not notarized or approved for publication.

The current local Developer ID certificate has a different publisher name from this personal project. It was not used. Obtain or explicitly confirm the intended publisher identity before a signed candidate is built. No certificate was created and no signing/account settings were changed.

## Local development updates

Keep the existing signed development identity/team for the installed trial. Capture `xcodebuild -showBuildSettings -json` using the same arguments as the successful build, then pass that JSON to:

```sh
python3 scripts/install-preview.py --build-settings /path/to/current-build-settings.json
```

The helper resolves that product, refuses a running setup app, a different publisher team, or an unrelated destination app, validates signatures, stages the exact bytes, and verifies the installed bundle. It retains the old app until validation/registration succeeds and restores it on failure. It registers the installed extension and removes only that exact source build's registration. It does not enable the extension or grant website access. After opening setup, reload Google Messages so the new listener takes over.

Preview 0.0.4 migrates the earlier `Safari OTP Prototype.app` installation to `Android OTP for Safari.app` using the same bundle identifiers and signing team. The updater keeps one installed copy and restores the earlier name if replacement fails. If both names already exist, it stops for inspection rather than choosing or deleting a copy.

End users will use the final DMG's drag-to-Applications flow; this script is for local development. Automatic updates are not implemented.

## Remaining release gates

Verify a naturally arriving OTP, long-idle/sleep behavior, and installation/update on a clean supported Mac. Complete publisher signing, notarization or App Store submission, and exact-distributable verification. Review privacy/support material, name, and license notices, then obtain public binary-release approval. Signing alone is not notarization; mounting the local candidate is not clean-Mac acceptance.
