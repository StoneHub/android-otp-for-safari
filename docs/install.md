# Install Android OTP for Safari Preview

These are draft instructions for the eventual verified download. Current local DMG candidates are unsigned or unnotarized and are not for distribution. Keep macOS security protections enabled. The public download link is pending.

## Requirements

An Apple silicon Mac with macOS 26 or later, Apple Intelligence enabled with its on-device model ready, and an Android phone paired with Google Messages for Web. The current test Mac runs macOS 27.2; macOS 26 has not been device-tested. Safari and the Messages conversation-list tab must remain open.

## First installation

1. Open the final signed/notarized download and drag Android OTP for Safari to Applications. Eject the disk image. Keep one installed copy of the app.
2. Open the app from Applications. Check Setup reports Apple Intelligence readiness and whether Safari's extension is enabled. These checks do not read your messages or run model inference.
3. Choose Open Safari Extension Settings, enable Android OTP for Safari, and allow website access to messages.google.com only. Setup can check whether the extension is enabled; website access is managed separately in Safari.
4. Choose Open Google Messages and sign in/pair your phone yourself. Leave the conversation list open. Reload it after granting access.
5. Open the Android OTP for Safari toolbar popup to check the listener. Automatic copying replaces your current clipboard; use its switch to pause whenever needed.
6. Select Enable Copy Notifications in setup and allow macOS alerts if you want copy-success banners. Alerts do not display the code or message. Confirm Copy notifications reports enabled.
7. Quit the setup app. Safari owns the bundled native extension; no helper service or login item is required.

## Updates

Quit the setup app before replacing it in Applications with the new, identically named app. Eject the downloaded image and remove older development copies. Open the updated app once and Check Setup, then reload Google Messages so its listener uses the updated extension. Confirm your pause setting and Google Messages access in Safari. Avoid keeping an app running directly from a disk image or Downloads.

The local development updater migrates the earlier Safari OTP Prototype name to Android OTP for Safari in preview 0.0.4. Safari's extension identity remains the same; check its enabled state and Google Messages permission after updating.

Automatic updates are not implemented. A release must publish a trusted download and accurate version/checksum information before this becomes an end-user workflow.

## Pause, disable, or remove

The popup switch pauses copying, including an in-flight model result. To stop the extension completely, disable it in Safari Settings → Extensions. Quit setup and move its containing app from Applications to Trash to remove it. There is no daemon, launch agent, or separate native host to uninstall. Safari manages any remaining extension settings.

## Troubleshooting

If no banner appears, check Android OTP for Safari in System Settings → Notifications and inspect the popup’s Copy notifications state; Focus can also affect presentation. A model error means nothing was copied. If setup reports the model unavailable, follow its Apple Intelligence status and check again after enabling the feature or finishing the model download. If Safari's extension state cannot be checked, open Safari Settings → Extensions manually. If the listener is missing or old, confirm Google Messages access and reload the signed-in conversation list. A fresh listener baselines existing previews; it does not copy old messages.

Real-message accuracy and idle/sleep behavior remain under validation. Report status metadata and fictional examples only; never post real codes, message text, phone numbers, or account details.
