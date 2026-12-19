"""Unit tests for safe preparation of a disposable Android project."""
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ci"))
from prepare_shadow_milestone import ADS_ID, BASE_ID, configure, milestone_identity


class MilestoneTests(unittest.TestCase):
    def project(self, root, extension, appid, ads=""):
        app = root / "android/app"
        manifest = app / "src/main/AndroidManifest.xml"
        manifest.parent.mkdir(parents=True)
        quote = '"' if extension == ".kts" else "'"
        gradle = app / ("build.gradle" + extension)
        gradle.write_text(f'android {{\n namespace = "{BASE_ID}"\n defaultConfig {{\n applicationId {"= " if extension else ""}{quote}{appid}{quote}\n }}\n}}\n')
        manifest.write_text(f'<manifest xmlns:android="http://schemas.android.com/apk/res/android"><application android:label="old" android:name="${{applicationName}}">{ads}</application></manifest>')
        return gradle, manifest

    def test_separate_package_kotlin_and_groovy(self):
        for extension in (".kts", ""):
            with self.subTest(extension=extension), tempfile.TemporaryDirectory() as direct:
                root = Path(direct)
                gradle, manifest = self.project(root, extension, BASE_ID)
                package, label = milestone_identity("30")
                self.assertEqual(configure(root,"30"), BASE_ID+".ssv30test")
                self.assertNotEqual(package, BASE_ID)
                self.assertIn(f'namespace = "{BASE_ID}"',gradle.read_text())
                self.assertIn(package,gradle.read_text())
                self.assertIn(label,manifest.read_text())
                self.assertIn(ADS_ID,manifest.read_text())
                before=gradle.read_text(),manifest.read_text()
                configure(root,"30")
                self.assertEqual(before,(gradle.read_text(),manifest.read_text()))

    def test_wrong_package_is_not_changed(self):
        with tempfile.TemporaryDirectory() as direct:
            root=Path(direct)
            gradle,manifest=self.project(root,".kts","com.example.other")
            before=gradle.read_text(),manifest.read_text()
            with self.assertRaises(ValueError):
                configure(root,"30")
            self.assertEqual(before,(gradle.read_text(),manifest.read_text()))

    def test_non_test_admob_config_is_rejected(self):
        with tempfile.TemporaryDirectory() as direct:
            root=Path(direct)
            gradle,manifest=self.project(root,".kts",BASE_ID,'<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="production"/>')
            before=gradle.read_text(),manifest.read_text()
            with self.assertRaises(ValueError):
                configure(root,"30")
            self.assertEqual(before,(gradle.read_text(),manifest.read_text()))


if __name__ == "__main__":
    unittest.main()
