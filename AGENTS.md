# Safari OTP

Keep Apple's on-device Foundation Models extraction and a single bundled Safari product as the core workflow. Safari owns extension execution; the containing app is setup UI.

## Privacy and validation

Use fictional fixtures. Keep real messages, codes, senders, clipboard contents, signing identities, and machine-specific receipts out of shared files and logs. `evidence/` is local-only. Preserve Google Messages website scope unless Monroe approves a change.

Read `docs/validation.md` before changing detection, native messaging, extraction, or clipboard behavior. Separate synthetic evidence from real-message acceptance. Keep public claims within verified scenarios. Read `docs/marketing.md` when changing promo material.

Generate the Xcode project from `project.yml`; supply the team locally. A successful build does not prove live detection. Artwork remains a draft until integrated and checked in an installed build.

## Delivery speed (solo repository)

Monroe is the only user. Merge authorized fixes and features to the default branch once the affected build and meaningful behavioral checks available in your environment pass. Keep Actions manual-only and prune superseded code, tests, and instructions in the touched area. Broaden checks when affected boundaries, failures, or unresolved risks warrant it. Do not wait on CI runners or per-PR device validation. Monroe's end-to-end use when he updates is the acceptance test. Say plainly what relevant checks you could not run, leave a short "test when you sit down" list in the PR, and fix forward on breakage before starting new work. Data, secrets, installs on his devices, destructive actions and public releases keep their own gates.
