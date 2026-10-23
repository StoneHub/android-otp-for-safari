#!/usr/bin/env python3
"""Install the current resolved, signed local preview, preserving a rollback copy until verified."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from release_support import APP_ID, read_plist, require, tree_hashes


def bundle_id(app):
    return read_plist(Path(app) / "Contents/Info.plist").get("CFBundleIdentifier")


def replace_bundle(source, destination, validate, after_install=lambda _: None, previous_destination=None):
    source, destination = Path(source), Path(destination)
    previous_destination = Path(previous_destination) if previous_destination else destination
    require(previous_destination.parent == destination.parent, "App rename must stay in the same installation folder.")
    require(previous_destination == destination or not destination.exists(), "Both app names are installed; inspect them before updating.")
    require(not destination.is_symlink() and not previous_destination.is_symlink(), "Installed app is a symlink; inspect it before updating.")
    require(source.resolve() != destination.resolve(), "Build source is already the installed app.")
    require(bundle_id(source) == APP_ID, "Unexpected source bundle identifier.")
    if previous_destination.exists():
        require(bundle_id(previous_destination) == APP_ID, "Destination belongs to a different app.")
    validate(source)
    expected = tree_hashes(source)
    stage = Path(tempfile.mkdtemp(prefix=".SafariOTP-install-", suffix=".noindex", dir=destination.parent))
    cleanup = True
    try:
        prepared = stage / "prepared.app"
        subprocess.run(["ditto", str(source), str(prepared)], check=True)
        require(tree_hashes(prepared) == expected, "Prepared copy differs from the checked build.")
        previous = stage / "previous.app"
        had_previous = previous_destination.exists()
        if had_previous:
            os.replace(previous_destination, previous)
        try:
            os.replace(prepared, destination)
            require(tree_hashes(destination) == expected, "Installed files differ from the checked build.")
            validate(destination)
            after_install(destination)
        except BaseException:
            try:
                if destination.exists():
                    shutil.rmtree(destination)
                if had_previous:
                    os.replace(previous, previous_destination)
            except Exception as error:
                cleanup = False
                raise RuntimeError(f"Rollback needs manual recovery. Previous app retained at {previous}") from error
            raise
    finally:
        if cleanup:
            shutil.rmtree(stage)
    return expected


def signing_team(app):
    result = subprocess.run(["codesign", "-d", "--verbose=4", str(app)], capture_output=True, text=True, check=True)
    return next((line.split("=", 1)[1] for line in result.stderr.splitlines() if line.startswith("TeamIdentifier=")), None)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build-settings", required=True, type=Path, help="JSON from the current matching xcodebuild -showBuildSettings invocation")
    args = parser.parse_args()
    settings = next(item["buildSettings"] for item in json.loads(args.build_settings.read_text()) if item["target"] == "SafariOTPPrototype")
    source = Path(settings["TARGET_BUILD_DIR"]) / settings["FULL_PRODUCT_NAME"]
    destination = Path("/Applications/Android OTP for Safari.app")
    legacy = Path("/Applications/Safari OTP Prototype.app")
    previous = legacy if legacy.exists() else destination
    require(not legacy.exists() or not destination.exists(), "Both app names are installed; inspect them before updating.")
    team = signing_team(source)
    require(team not in (None, "not set"), "Local preview must be signed by an identified development team.")
    if previous.exists():
        require(signing_team(previous) == team, "Publisher team changed; review before replacing the installed app.")
    processes = subprocess.check_output(["ps", "-A", "-o", "comm="], text=True).splitlines()
    require(not any(line.strip().startswith(str(app / "Contents/MacOS") + "/")
                    for app in (destination, legacy, source) for line in processes),
            "Quit the setup app before updating. Safari can remain open.")

    def validate(app):
        subprocess.run(["codesign", "--verify", "--deep", "--strict", str(app)], check=True)
        require(signing_team(app) == team, "Unexpected publisher team.")
        extension = app / "Contents/PlugIns/SafariOTPExtension.appex"
        require(bundle_id(extension) == APP_ID + ".Extension" and signing_team(extension) == team, "Native extension identity changed.")
        manifest = json.loads((extension / "Contents/Resources/manifest.json").read_text())
        require(manifest.get("host_permissions") == ["https://messages.google.com/*"], "Website permissions changed; review before updating.")

    def register(app):
        extension = "Contents/PlugIns/SafariOTPExtension.appex"
        subprocess.run(["pluginkit", "-a", str(app / extension)], check=True)

    hashes = replace_bundle(source, destination, validate, register, previous_destination=previous)
    # Remove only this exact build's duplicate registration, never another checkout or installed app.
    subprocess.run(["pluginkit", "-r", str(source / "Contents/PlugIns/SafariOTPExtension.appex")], check=True)
    print(f"Installed current build at {destination}; {len(hashes)} bundle files match; strict signature valid. Open it once, then reload Google Messages.")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, RuntimeError, subprocess.CalledProcessError) as error:
        raise SystemExit(str(error))
