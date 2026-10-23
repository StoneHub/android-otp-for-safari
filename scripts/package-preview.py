#!/usr/bin/env python3
"""Build and inspect a local DMG candidate. Never uploads, notarizes, installs, or publishes."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

from release_support import require, tree_hashes, verify_identity, verify_release, verify_signed_app


ROOT = Path(__file__).resolve().parents[1]
APP_NAME = "Android OTP for Safari.app"


def run(command, **kwargs):
    return subprocess.run(command, check=True, **kwargs)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mode", choices=["candidate", "developer-id"], default="candidate")
    parser.add_argument("--identity", help="Exact Developer ID certificate SHA-1 fingerprint; no automatic selection")
    parser.add_argument("--team", help="Explicitly selected publisher team; must match the certificate")
    parser.add_argument("--output-dir", type=Path, default=ROOT / "artifacts")
    args = parser.parse_args()
    require(shutil.which("xcodegen"), "Install XcodeGen before packaging.")
    signed = args.mode == "developer-id"
    if signed:
        identities = subprocess.check_output(["security", "find-identity", "-v", "-p", "codesigning"], text=True)
        verify_identity(args.identity, args.team, identities)
    else:
        require(not args.identity and not args.team, "Signing options require --mode developer-id.")
    run(["xcodegen", "generate"], cwd=ROOT)
    dirty = bool(subprocess.check_output(["git", "status", "--porcelain", "--untracked-files=normal"], cwd=ROOT, text=True).strip())
    require(not signed or not dirty, "Commit tracked changes before building a signed candidate.")
    commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    output = args.output_dir.expanduser().resolve()
    output.mkdir(parents=True, exist_ok=True)
    scratch = ROOT / ".scratch"
    scratch.mkdir(exist_ok=True)
    run(["sh", "scripts/check.sh"], cwd=ROOT)
    with tempfile.TemporaryDirectory(prefix="package-", suffix=".noindex", dir=scratch) as temporary:
        work = Path(temporary)
        derived = work / "build.noindex"
        build = ["xcodebuild", "-project", "SafariOTPPrototype.xcodeproj", "-scheme", "SafariOTPPrototype",
                 "-configuration", "Release", "-destination", "generic/platform=macOS",
                 "-derivedDataPath", str(derived), "ARCHS=arm64", "ONLY_ACTIVE_ARCH=NO"]
        build += ([f"DEVELOPMENT_TEAM={args.team}", f"CODE_SIGN_IDENTITY={args.identity}", "CODE_SIGN_STYLE=Manual"]
                  if signed else ["CODE_SIGNING_ALLOWED=NO"])
        # Build logs are local and may contain signing or machine metadata.
        evidence = ROOT / "evidence"
        evidence.mkdir(exist_ok=True)
        with (evidence / "package-build.log").open("w") as log:
            run(build + ["-resultBundlePath", str(work / "build.xcresult"), "build"], cwd=ROOT, stdout=log, stderr=subprocess.STDOUT)
        raw = subprocess.check_output(build + ["-showBuildSettings", "-json"], cwd=ROOT, stderr=subprocess.DEVNULL)
        settings = next(i["buildSettings"] for i in json.loads(raw) if i["target"] == "SafariOTPPrototype")
        built = Path(settings["TARGET_BUILD_DIR"]) / settings["FULL_PRODUCT_NAME"]
        metadata = verify_release(built)
        if signed:
            verify_signed_app(built, args.team)
        stage = work / "contents"
        stage.mkdir()
        app = stage / APP_NAME
        run(["ditto", str(built), str(app)])
        expected = tree_hashes(built)
        require(expected == tree_hashes(app), "Staged app differs from the current build.")
        (stage / "Applications").symlink_to("/Applications")
        warning = "LOCAL PACKAGING CANDIDATE — NOT FOR DISTRIBUTION\nThis app has not been notarized or validated with a real incoming OTP. Do not bypass macOS security warnings.\n\n"
        instructions = (ROOT / "docs/install.md").read_text()
        (stage / "Read Me.txt").write_text(warning + instructions)
        (stage / "Privacy.txt").write_text((ROOT / "PRIVACY.md").read_text())
        suffix = "signed-candidate" if signed else "unsigned-candidate"
        name = f"AndroidOTPForSafari-{metadata['version']}-arm64-{suffix}"
        image = output / (name + ".dmg")
        receipt = output / (name + ".json")
        require(not image.exists() and not receipt.exists(), "Candidate already exists; choose an empty output directory.")
        run(["hdiutil", "create", "-format", "UDZO", "-volname", "Android OTP for Safari", "-srcfolder", str(stage), str(image)], stdout=subprocess.DEVNULL)
        mounted = work / "mounted"
        mounted.mkdir()
        attached = False
        try:
            run(["hdiutil", "attach", "-readonly", "-nobrowse", "-mountpoint", str(mounted), str(image)], stdout=subprocess.DEVNULL)
            attached = True
            require(tree_hashes(mounted / APP_NAME) == expected, "Mounted DMG app differs from the checked build.")
            verify_release(mounted / APP_NAME)
            require((mounted / "Applications").is_symlink() and (mounted / "Applications").readlink() == Path("/Applications"), "Applications shortcut is missing.")
            if signed:
                verify_signed_app(mounted / APP_NAME, args.team)
        except Exception:
            image.unlink(missing_ok=True)
            raise
        finally:
            if attached:
                run(["hdiutil", "detach", str(mounted)], stdout=subprocess.DEVNULL)
        receipt.write_text(json.dumps({**metadata, "artifact": image.name,
            "sha256": hashlib.sha256(image.read_bytes()).hexdigest(), "sourceCommit": commit,
            "trackedSourceDirty": dirty, "architecture": "arm64", "signing": args.mode,
            "notarized": False, "realOTPVerified": False, "distributionReady": False,
            "mountedPayloadMatchesBuild": True, "appFileCount": len(expected)}, indent=2) + "\n")
        print(f"Verified local candidate: {image}\nReceipt: {receipt}\nNot notarized or ready for public distribution.")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        raise SystemExit(str(error))
