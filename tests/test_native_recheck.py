"""The native recheck uses the exact prior artifact and does not build/publish a new APK."""
import unittest
from pathlib import Path

class NativeRecheckTests(unittest.TestCase):
    def test_v340_pinned_signed_artifact_and_briar(self):
        yml=(Path(__file__).resolve().parents[1]/'.github/workflows/shadow-siege-v340-native-recheck.yml').read_text()
        for expected in ('51424764431','f046fd269e15b0f7dd0805ce0a993e5374384193','ShadowSiege-V340-Test','ssv340test','SHADOW_ANDROID_BRIAR_GROVE: "1"','sha256sum --check','apksigner','actions: read'):
            self.assertIn(expected,yml)
        self.assertNotIn('contents: write',yml)

    def test_v330_pinned_signed_artifact_and_lotus(self):
        yml=(Path(__file__).resolve().parents[1]/'.github/workflows/shadow-siege-v330-native-recheck.yml').read_text()
        for expected in ('51415603405','11dc28706466ff959c8c564e49307fe0c39dac90','ShadowSiege-V330-Test','ssv330test','SHADOW_ANDROID_LOTUS_RELAY: "1"','sha256sum --check','apksigner','actions: read'):
            self.assertIn(expected,yml)
        self.assertNotIn('contents: write',yml)
        self.assertNotIn('Build side-by-side test APK',yml)

    def test_exact_v350_rebuild_carries_only_corrected_test(self):
        yml=(Path(__file__).resolve().parents[1]/'.github/workflows/shadow-siege-v350-exact-rebuild.yml').read_text()
        for expected in ('b6fe61f8ebd9829978251f1b4f109a961f54ba98','git diff --quiet -- assets/web','tests/shadow-siege-achievements.py','tests/shadow-siege-hunter.py','e7b69d8b3266407fcad4b53229ebcefe02ea8539','git diff --name-only','Source-verification.txt',"SHADOW_MILESTONE: '350'",'Play mobile checks from the packaged APK assets'):
            self.assertIn(expected,yml)
        self.assertNotIn('contents: write',yml)

    def test_exact_v380_rebuild_changes_only_budget_test(self):
        yml=(Path(__file__).resolve().parents[1]/'.github/workflows/shadow-siege-v380-exact-rebuild.yml').read_text()
        for expected in ('d66c27ef2c0aa16feed4b266f7805703dc6089a0','git diff --quiet -- assets/web','tests/shadow-siege-guardian-budget.py','git diff --name-only','Source-verification.txt','Play mobile checks from the packaged APK assets'):
            self.assertIn(expected,yml)
        self.assertNotIn('contents: write',yml)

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
