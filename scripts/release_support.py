"""Local release checks; no signing, account changes, or network calls."""
import hashlib
import json
from pathlib import Path
import plistlib
import re
import subprocess


APP_ID = "dev.monroe.SafariOTPPrototype"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def read_plist(path):
    with Path(path).open("rb") as stream:
        return plistlib.load(stream)


def verify_identity(identity, team, identities):
    require(re.fullmatch(r"[0-9A-Fa-f]{40}", identity or ""), "Supply an exact certificate SHA-1 fingerprint.")
    require(re.fullmatch(r"[A-Z0-9]{10}", team or ""), "Supply the explicitly chosen publisher team.")
    matches = re.findall(r'([0-9A-Fa-f]{40}) "([^"]+)"', identities)
    names = [name for fingerprint, name in matches if fingerprint.lower() == identity.lower()]
    require(len(set(names)) == 1, "The chosen certificate is not an available signing identity.")
    name = names[0]
    require(name.startswith("Developer ID Application: "), "Public direct distribution requires Developer ID Application signing.")
    require(name.endswith(f"({team})"), "Certificate publisher team does not match the explicitly chosen team.")
    return name


def verify_release(app):
    app = Path(app)
    contents = app / "Contents"
    extension = contents / "PlugIns/SafariOTPExtension.appex/Contents"
    resources = extension / "Resources"
    info = read_plist(contents / "Info.plist")
    extension_info = read_plist(extension / "Info.plist")
    manifest = json.loads((resources / "manifest.json").read_text())
    require(info.get("CFBundleIdentifier") == APP_ID, "Unexpected app identifier.")
    require(extension_info.get("CFBundleIdentifier") == APP_ID + ".Extension", "Unexpected extension identifier.")
    version = info["CFBundleShortVersionString"]
    require(version == extension_info.get("CFBundleShortVersionString") == manifest.get("version"), "App, extension, and browser versions differ.")
    require(info.get("CFBundleVersion") == extension_info.get("CFBundleVersion"), "App and extension build numbers differ.")
    require(manifest.get("host_permissions") == ["https://messages.google.com/*"], "Website access widened beyond Google Messages.")
    require(set(manifest.get("permissions", [])) == {"nativeMessaging", "storage"}, "Browser permissions changed; review before packaging.")
    require(manifest.get("content_scripts") == [{"matches": ["https://messages.google.com/web/*"], "js": ["content.js"], "run_at": "document_idle"}], "Unexpected content script scope.")
    require((resources / "build-config.js").read_text().strip() == "globalThis.SAFARI_OTP_DEBUG = false;", "Development build flag is enabled.")
    require(not (resources / "fixture.html").exists() and not (resources / "fixture.js").exists(), "Development fixture included.")
    require(info.get("CFBundleIconFile") == "AppIcon" and (contents / "Resources/AppIcon.icns").is_file(), "App icon is missing.")
    for folder, metadata in [(contents, info), (extension, extension_info)]:
        binary = folder / "MacOS" / metadata["CFBundleExecutable"]
        require(binary.is_file(), "Packaged executable is missing.")
        archs = subprocess.check_output(["/usr/bin/lipo", "-archs", str(binary)], text=True).split()
        require("arm64" in archs, "The build lacks Apple silicon support.")
    require(b"synthetic-fixture" not in (extension / "MacOS" / extension_info["CFBundleExecutable"]).read_bytes(), "Native synthetic-source support is enabled.")
    return {"version": version, "build": info["CFBundleVersion"], "bundleIdentifier": APP_ID}


def tree_hashes(root):
    root = Path(root)
    result = {}
    for path in sorted(root.rglob("*")):
        relative = str(path.relative_to(root))
        if path.is_symlink():
            result[relative] = "symlink:" + str(path.readlink())
        elif path.is_file():
            result[relative] = hashlib.sha256(path.read_bytes()).hexdigest()
    return result


def verify_signed_app(app, team):
    subprocess.run(["/usr/bin/codesign", "--verify", "--deep", "--strict", str(app)], check=True)
    for bundle in [Path(app), Path(app) / "Contents/PlugIns/SafariOTPExtension.appex"]:
        result = subprocess.run(["/usr/bin/codesign", "-d", "--verbose=4", str(bundle)], capture_output=True, text=True, check=True)
        details = result.stderr
        require(f"TeamIdentifier={team}\n" in details, "Signed bundle has the wrong publisher team.")
        require("Authority=Developer ID Application:" in details, "Bundle is not Developer ID signed.")
        require(re.search(r"(?m)^CodeDirectory .*flags=0x[0-9a-fA-F]+\([^)]*\bruntime\b", details), "Hardened runtime is missing.")
        entitlements = subprocess.run(["/usr/bin/codesign", "-d", "--entitlements", ":-", str(bundle)], capture_output=True, check=True)
        values = plistlib.loads(entitlements.stdout)
        require(not values.get("com.apple.security.get-task-allow"), "Debugging entitlement is enabled.")
        require(values.get("com.apple.security.app-sandbox") is True, "App Sandbox is disabled.")
