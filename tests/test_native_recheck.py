"""The native recheck uses the exact prior artifact and does not build/publish a new APK."""
import unittest
from pathlib import Path

class NativeRecheckTests(unittest.TestCase):
    def test_pinned_source_and_artifact(self):
        yml=(Path(__file__).resolve().parents[1]/'.github/workflows/shadow-siege-v320-native-recheck.yml').read_text()
        self.assertIn("51403506260",yml)
        self.assertIn("3cb58b63a8641c7c11ace2bb6247b02dedc346e9",yml)
        self.assertIn("name: ShadowSiege-V320-Test",yml)
        self.assertIn("ssv320test",yml)
        self.assertIn("sha256sum --check",yml)
        self.assertIn("apksigner",yml)
        self.assertNotIn("Build side-by-side test APK",yml)
        self.assertIn("actions: read",yml)
        self.assertNotIn("contents: write",yml)

if __name__=='__main__':
    unittest.main()
