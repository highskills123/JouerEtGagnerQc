"""The native recheck uses the exact prior artifact and does not build/publish a new APK."""
import unittest
from pathlib import Path

class NativeRecheckTests(unittest.TestCase):
    def test_v430_exact_rebuild_changes_only_profile_touch_test(self):
        root=Path(__file__).resolve().parents[1]
        yml=(root/'.github/workflows/shadow-siege-v430-exact-rebuild.yml').read_text()
        for expected in ('4e80da493e999277f7c190a5a715d09cc87afa90','git diff --quiet -- assets/web','tests/shadow-siege-profile-next.py','tests/recheck/shadow-siege-v430-profile-next.py','git diff --name-only','Source-verification.txt',"SHADOW_MILESTONE: '430'",'Play mobile checks from the packaged APK assets'):
            self.assertIn(expected,yml)
        self.assertNotIn('contents: write',yml)
        corrected=(root/'tests/recheck/shadow-siege-v430-profile-next.py').read_text()
        self.assertIn('document.elementFromPoint',corrected)
        self.assertIn('page.touchscreen.tap',corrected)
        self.assertNotIn('force=True',corrected)
        self.assertIn('0/24 CLEARED',corrected)

    def test_v410_pinned_signed_artifact_and_beacon(self):
        root=Path(__file__).resolve().parents[1]
        yml=(root/'.github/workflows/shadow-siege-v410-native-recheck.yml').read_text()
        for expected in ('51475456412','8b87fe58e168966e9b08257d620940ce4ee4eaa0','17723566811','sha256:f41ce28e9301e0d9cf505b484c01c48b7bc64056a9dced4733bc481d2c1cfda5','ShadowSiege-V410-Test','ssv410test','SHADOW_ANDROID_BEACON_NETWORK: "1"','sha256sum --check','apksigner','actions: read'):
            self.assertIn(expected,yml)
        self.assertNotIn('contents: write',yml)
        self.assertNotIn('Build side-by-side test APK',yml)

    def test_v400_pinned_signed_artifact_and_dynamic_realm_label(self):
        root=Path(__file__).resolve().parents[1]
        yml=(root/'.github/workflows/shadow-siege-v400-native-recheck.yml').read_text()
        for expected in ('51471654968','4142395f0e27f07d2fe7705c952b3a6676ae25c2','17722128781','sha256:bc693b41f8122c6d32611b0fd3f1867592eb6c3dbf9cce18aac27482d4146050','ShadowSiege-V400-Test','ssv400test','SHADOW_ANDROID_REEF_TRIAL: "1"','SHADOW_ANDROID_OATH_WATCH: "1"','sha256sum --check','apksigner','actions: read'):
            self.assertIn(expected,yml)
        self.assertNotIn('contents: write',yml)
        self.assertNotIn('Build side-by-side test APK',yml)
        import re
        screen=r"^Campaign (?:Twelve|[1-9][0-9]*) realms$"
        self.assertIn(screen,(root/'ci/shadow_android_smoke.py').read_text())
        for label in ('Campaign Twelve realms','Campaign 23 realms','Campaign 24 realms'):
            self.assertIsNotNone(re.fullmatch(screen,label))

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
