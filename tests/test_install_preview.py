import importlib.util
from pathlib import Path
import plistlib
import sys
import tempfile
import unittest

SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"
sys.path.insert(0, str(SCRIPTS))
spec = importlib.util.spec_from_file_location("install_preview", SCRIPTS / "install-preview.py")
install = importlib.util.module_from_spec(spec)
spec.loader.exec_module(install)


class InstallRecoveryChecks(unittest.TestCase):
    def app(self, path, value, identifier=install.APP_ID):
        (path / "Contents").mkdir(parents=True)
        (path / "Contents/Info.plist").write_bytes(plistlib.dumps({"CFBundleIdentifier": identifier}))
        (path / "Contents/payload").write_text(value)
        return path

    def test_validated_update_replaces_only_the_owned_app(self):
        with tempfile.TemporaryDirectory() as root:
            root = Path(root)
            source = self.app(root / "source.app", "new")
            target = self.app(root / "target.app", "old")
            (root / "unrelated.txt").write_text("preserve")
            install.replace_bundle(source, target, lambda _: None)
            self.assertEqual((target / "Contents/payload").read_text(), "new")
            self.assertEqual((root / "unrelated.txt").read_text(), "preserve")
            self.assertFalse(list(root.glob(".SafariOTP-install-*")))

    def test_failed_post_install_validation_restores_the_previous_app(self):
        with tempfile.TemporaryDirectory() as root:
            root = Path(root)
            source = self.app(root / "source.app", "new")
            target = self.app(root / "target.app", "old")
            def reject(_):
                raise ValueError("registration failed")
            with self.assertRaisesRegex(ValueError, "registration failed"):
                install.replace_bundle(source, target, lambda _: None, reject)
            self.assertEqual((target / "Contents/payload").read_text(), "old")

    def test_an_unrelated_destination_is_preserved(self):
        with tempfile.TemporaryDirectory() as root:
            root = Path(root)
            source = self.app(root / "source.app", "new")
            target = self.app(root / "target.app", "unrelated", "com.example.other")
            with self.assertRaisesRegex(ValueError, "different app"):
                install.replace_bundle(source, target, lambda _: None)
            self.assertEqual((target / "Contents/payload").read_text(), "unrelated")

    def test_app_rename_leaves_one_updated_copy(self):
        with tempfile.TemporaryDirectory() as root:
            root = Path(root)
            source = self.app(root / "source.app", "new")
            previous = self.app(root / "old-name.app", "old")
            destination = root / "new-name.app"
            install.replace_bundle(source, destination, lambda _: None, previous_destination=previous)
            self.assertFalse(previous.exists())
            self.assertEqual((destination / "Contents/payload").read_text(), "new")

    def test_failed_rename_restores_previous_name_and_contents(self):
        with tempfile.TemporaryDirectory() as root:
            root = Path(root)
            source = self.app(root / "source.app", "new")
            previous = self.app(root / "old-name.app", "old")
            destination = root / "new-name.app"
            def reject(_):
                raise ValueError("registration failed")
            with self.assertRaisesRegex(ValueError, "registration failed"):
                install.replace_bundle(source, destination, lambda _: None, reject, previous_destination=previous)
            self.assertFalse(destination.exists())
            self.assertEqual((previous / "Contents/payload").read_text(), "old")


if __name__ == "__main__":
    unittest.main()
