import sys
from pathlib import Path
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from release_support import verify_identity


class PublisherIdentityChecks(unittest.TestCase):
    fingerprint = "1" * 40
    team = "AB12CD34EF"

    def identity_list(self, name):
        return f'  1) {self.fingerprint} "{name}"\n  1 valid identities found\n'

    def test_exact_developer_id_and_explicit_team_match(self):
        name = f"Developer ID Application: Fictional Publisher ({self.team})"
        self.assertEqual(verify_identity(self.fingerprint, self.team, self.identity_list(name)), name)

    def test_different_publisher_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "publisher team"):
            verify_identity(self.fingerprint, self.team, self.identity_list("Developer ID Application: Someone Else (ZZ99YY88XX)"))

    def test_development_certificate_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "Developer ID Application"):
            verify_identity(self.fingerprint, self.team, self.identity_list(f"Apple Development: Fictional Publisher ({self.team})"))

    def test_no_automatic_identity_or_team_selection(self):
        for fingerprint, team in [(None, self.team), ("Developer ID Application", self.team), (self.fingerprint, None)]:
            with self.subTest(fingerprint=fingerprint, team=team), self.assertRaises(ValueError):
                verify_identity(fingerprint, team, "")

    def test_unavailable_identity_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "not an available"):
            verify_identity(self.fingerprint, self.team, "")


if __name__ == "__main__":
    unittest.main()
