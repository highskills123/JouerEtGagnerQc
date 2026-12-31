"""Regression checks for the exact installed-package contract."""
from pathlib import Path
import tempfile
import shutil
import unittest
from android_ci_identity import ROOT, current_identity, verify
from prepare_android_milestone import roll_text

class IdentityContractTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        base = Path(self.tmp.name)
        self.root = base / "shadow-siege-native"
        (self.root / "tests").mkdir(parents=True)
        (base / ".github/workflows").mkdir(parents=True)
        self.identity = current_identity()
        shutil.copy(ROOT / "export_presets.cfg", self.root)
        shutil.copy(ROOT.parent / ".github/workflows/shadow-siege-native-android.yml",
                    base / ".github/workflows")
        files = list((ROOT / "tests").glob("android_*_ci.sh"))
        files += list((ROOT / "tests").glob(f"android_v{self.identity.version}_*.py"))
        files += [ROOT / "tests/android_smoke.py"]
        for path in files:
            shutil.copy(path, self.root / "tests")
    def tearDown(self):
        self.tmp.cleanup()
    def mutate(self, relative, old, new):
        path = self.root / relative
        original = path.read_text()
        self.assertIn(old, original)
        path.write_text(original.replace(old, new, 1))
    def test_exact(self):
        verify(self.root)
    def test_stale_export_package(self):
        self.mutate("export_presets.cfg", self.identity.package, "com.shadow.siege.nativev1test")
        with self.assertRaisesRegex(ValueError, "version/package mismatch"):
            verify(self.root)
    def test_stale_wrapper(self):
        self.mutate("tests/android_pvp_ci.sh", "android_v${version}_pvp.py", "android_v1170_pvp.py")
        with self.assertRaisesRegex(ValueError, "Stale or unresolved wrapper"):
            verify(self.root)
    def test_stale_scenario(self):
        self.mutate(f"tests/android_v{self.identity.version}_team_pvp.py", self.identity.package,
                    "com.shadow.siege.nativev1170test")
        with self.assertRaisesRegex(ValueError, "Wrong installed package"):
            verify(self.root)
    def test_asset_dimensions_are_not_release_identity(self):
        self.mutate(f"tests/android_v{self.identity.version}_moonbridge_pvp.py", "1402 1122", f"{self.identity.version} 1122")
        with self.assertRaisesRegex(ValueError, "Original arena art evidence changed"):
            verify(self.root)
    def test_portrait_art_dimensions_are_not_identity(self):
        self.mutate(f"tests/android_v{self.identity.version}_spire_custom.py", "961 1536 41", "961 1430 41")
        with self.assertRaisesRegex(ValueError, "Original arena art evidence changed"):
            verify(self.root)
    def test_catacombs_portrait_dimensions_are_not_identity(self):
        self.mutate(f"tests/android_v{self.identity.version}_maze_catacombs.py", "855 1536", "855 1480")
        with self.assertRaisesRegex(ValueError, "Original arena art evidence changed"):
            verify(self.root)
    def test_scoped_roll_preserves_art_size_and_unrelated_numbers(self):
        raw="nativev1402test android_v1402_moonbridge_pvp.py android-v1402-evidence v1402-video V1402-Test.apk versionCode='1402' SS_NATIVE_MOONBRIDGE_ART 1402 1122 cost 1402"
        expected="nativev1411test android_v1411_moonbridge_pvp.py android-v1411-evidence v1411-video V1411-Test.apk versionCode='1411' SS_NATIVE_MOONBRIDGE_ART 1402 1122 cost 1402"
        self.assertEqual(roll_text(raw,1402,1411),expected)
    def test_stale_main(self):
        self.mutate("tests/android_smoke.py", "current_identity().package", '"com.shadow.siege.nativev1170test"')
        with self.assertRaisesRegex(ValueError, "Main installed smoke"):
            verify(self.root)
if __name__ == "__main__":
    unittest.main()
