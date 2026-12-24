"""Unit tests for safe preparation of a disposable Android project."""
import sys
import tempfile
import unittest
from pathlib import Path
from zipfile import ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ci"))
from prepare_shadow_milestone import ADS_ID, BASE_ID, configure, milestone_identity
from verify_shadow_milestone import CORE_ASSETS, verify_assets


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

    def test_v60_does_not_replace_any_prior_milestone_app(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17", "30", "40", "50"))}
        package, label = milestone_identity("60")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv60test")
        self.assertEqual(label, "Shadow Siege V60 Test")

    def test_v70_does_not_replace_any_prior_milestone_app(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17", "30", "40", "50", "60"))}
        package, label = milestone_identity("70")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv70test")
        self.assertEqual(label, "Shadow Siege V70 Test")

    def test_v80_does_not_replace_any_prior_milestone_app(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17", "30", "40", "50", "60", "70"))}
        package, label = milestone_identity("80")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv80test")
        self.assertEqual(label, "Shadow Siege V80 Test")

    def test_v90_does_not_replace_any_prior_milestone_app(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17", "30", "40", "50", "60", "70", "80"))}
        package, label = milestone_identity("90")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv90test")
        self.assertEqual(label, "Shadow Siege V90 Test")

    def test_v100_does_not_replace_any_prior_milestone_app(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17", "30", "40", "50", "60", "70", "80", "90"))}
        package, label = milestone_identity("100")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv100test")
        self.assertEqual(label, "Shadow Siege V100 Test")

    def test_v110_does_not_replace_any_prior_milestone_app(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17", "30", "40", "50", "60", "70", "80", "90", "100"))}
        package, label = milestone_identity("110")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv110test")
        self.assertEqual(label, "Shadow Siege V110 Test")

    def test_v120_does_not_replace_v110_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110"))}
        package, label = milestone_identity("120")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv120test")
        self.assertEqual(label, "Shadow Siege V120 Test")

    def test_v130_does_not_replace_v120_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120"))}
        package, label = milestone_identity("130")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv130test")
        self.assertEqual(label, "Shadow Siege V130 Test")

    def test_v140_does_not_replace_v130_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130"))}
        package, label = milestone_identity("140")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv140test")
        self.assertEqual(label, "Shadow Siege V140 Test")

    def test_v150_does_not_replace_v140_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140"))}
        package, label = milestone_identity("150")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv150test")
        self.assertEqual(label, "Shadow Siege V150 Test")

    def test_v160_does_not_replace_v150_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151"))}
        package, label = milestone_identity("160")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv160test")
        self.assertEqual(label, "Shadow Siege V160 Test")

    def test_v170_does_not_replace_v160_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160"))}
        package, label = milestone_identity("170")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv170test")
        self.assertEqual(label, "Shadow Siege V170 Test")

    def test_v180_does_not_replace_v170_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170"))}
        package, label = milestone_identity("180")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv180test")
        self.assertEqual(label, "Shadow Siege V180 Test")

    def test_v190_does_not_replace_v180_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180"))}
        package, label = milestone_identity("190")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv190test")
        self.assertEqual(label, "Shadow Siege V190 Test")

    def test_v200_does_not_replace_v190_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190"))}
        package, label = milestone_identity("200")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv200test")
        self.assertEqual(label, "Shadow Siege V200 Test")

    def test_v210_does_not_replace_v200_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200"))}
        package, label = milestone_identity("210")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv210test")
        self.assertEqual(label, "Shadow Siege V210 Test")

    def test_v220_does_not_replace_v210_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210"))}
        package, label = milestone_identity("220")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv220test")
        self.assertEqual(label, "Shadow Siege V220 Test")

    def test_v230_does_not_replace_v220_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220"))}
        package, label = milestone_identity("230")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv230test")
        self.assertEqual(label, "Shadow Siege V230 Test")

    def test_v240_does_not_replace_v230_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230"))}
        package, label = milestone_identity("240")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv240test")
        self.assertEqual(label, "Shadow Siege V240 Test")

    def test_v250_does_not_replace_v240_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240"))}
        package, label = milestone_identity("250")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv250test")
        self.assertEqual(label, "Shadow Siege V250 Test")

    def test_v260_does_not_replace_v250_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240","250"))}
        package, label = milestone_identity("260")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv260test")
        self.assertEqual(label, "Shadow Siege V260 Test")

    def test_v270_does_not_replace_v260_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240","250","260"))}
        package, label = milestone_identity("270")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv270test")
        self.assertEqual(label, "Shadow Siege V270 Test")

    def test_v280_does_not_replace_v270_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240","250","260","270"))}
        package, label = milestone_identity("280")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv280test")
        self.assertEqual(label, "Shadow Siege V280 Test")

    def test_v290_does_not_replace_v280_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240","250","260","270","280"))}
        package, label = milestone_identity("290")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv290test")
        self.assertEqual(label, "Shadow Siege V290 Test")

    def test_v300_does_not_replace_v290_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240","250","260","270","280","290"))}
        package, label = milestone_identity("300")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv300test")
        self.assertEqual(label, "Shadow Siege V300 Test")

    def test_v310_does_not_replace_v300_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240","250","260","270","280","290","300"))}
        package, label = milestone_identity("310")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv310test")
        self.assertEqual(label, "Shadow Siege V310 Test")

    def test_v320_does_not_replace_v310_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240","250","260","270","280","290","300","310"))}
        package, label = milestone_identity("320")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv320test")
        self.assertEqual(label, "Shadow Siege V320 Test")

    def test_v330_does_not_replace_v320_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240","250","260","270","280","290","300","310","320"))}
        package, label = milestone_identity("330")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv330test")
        self.assertEqual(label, "Shadow Siege V330 Test")

    def test_v340_does_not_replace_v330_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240","250","260","270","280","290","300","310","320","330"))}
        package, label = milestone_identity("340")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv340test")
        self.assertEqual(label, "Shadow Siege V340 Test")

    def test_v350_does_not_replace_v340_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","151","160","170","180","190","200","210","220","230","240","250","260","270","280","290","300","310","320","330","340"))}
        package, label = milestone_identity("350")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv350test")
        self.assertEqual(label, "Shadow Siege V350 Test")

    def test_v360_does_not_replace_v350_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","160","170","180","190","200","210","220","230","240","250","260","270","280","290","300","310","320","330","340","350"))}
        package, label = milestone_identity("360")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv360test")
        self.assertEqual(label, "Shadow Siege V360 Test")

    def test_v370_does_not_replace_v360_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","160","170","180","190","200","210","220","230","240","250","260","270","280","290","300","310","320","330","340","350","360"))}
        package, label = milestone_identity("370")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv370test")
        self.assertEqual(label, "Shadow Siege V370 Test")

    def test_v380_does_not_replace_v370_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17","30","40","50","60","70","80","90","100","110","120","130","140","150","160","170","180","190","200","210","220","230","240","250","260","270","280","290","300","310","320","330","340","350","360","370"))}
        package, label = milestone_identity("380")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv380test")
        self.assertEqual(label, "Shadow Siege V380 Test")

    def test_v390_does_not_replace_v380_or_prior_installations(self):
        old = {BASE_ID, *(milestone_identity(v)[0] for v in ("17",*(str(n) for n in range(30,390,10))))}
        package, label = milestone_identity("390")
        self.assertNotIn(package, old)
        self.assertEqual(package, BASE_ID + ".ssv390test")
        self.assertEqual(label, "Shadow Siege V390 Test")

    def test_v400_does_not_replace_v390_or_prior_installations(self):
        old={BASE_ID, *(milestone_identity(v)[0] for v in ("17",*(str(n) for n in range(30,400,10))))}
        package,label=milestone_identity("400")
        self.assertNotIn(package,old)
        self.assertEqual(package,BASE_ID+".ssv400test")
        self.assertEqual(label,"Shadow Siege V400 Test")

    def test_v410_does_not_replace_v400_or_prior_installations(self):
        old={BASE_ID, *(milestone_identity(v)[0] for v in ("17",*(str(n) for n in range(30,410,10))))}
        package,label=milestone_identity("410")
        self.assertNotIn(package,old)
        self.assertEqual(package,BASE_ID+".ssv410test")
        self.assertEqual(label,"Shadow Siege V410 Test")

    def test_v420_does_not_replace_v410_or_prior_installations(self):
        old={BASE_ID, *(milestone_identity(v)[0] for v in ("17",*(str(n) for n in range(30,420,10))))}
        package,label=milestone_identity("420")
        self.assertNotIn(package,old)
        self.assertEqual(package,BASE_ID+".ssv420test")
        self.assertEqual(label,"Shadow Siege V420 Test")

    def test_v430_does_not_replace_v420_or_prior_installations(self):
        old={BASE_ID, *(milestone_identity(v)[0] for v in ("17",*(str(n) for n in range(30,430,10))))}
        package,label=milestone_identity("430")
        self.assertNotIn(package,old)
        self.assertEqual(package,BASE_ID+".ssv430test")
        self.assertEqual(label,"Shadow Siege V430 Test")

    def test_public_gradle_cache_excludes_app_build_identity(self):
        yml=(Path(__file__).resolve().parents[1]/'.github/workflows/shadow-siege-apk.yml').read_text()
        cache=yml.split('Cache public Gradle dependencies only',1)[1].split('Build side-by-side test APK',1)[0]
        for expected in ('actions/cache@v4','~/.gradle/caches/modules-2','~/.gradle/wrapper/dists','pubspec.lock','android/gradle/wrapper/gradle-wrapper.properties'):
            self.assertIn(expected,cache)
        self.assertNotIn('android/app/build',cache)
        self.assertNotIn('local.properties',cache)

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

    def test_packaged_core_assets_must_match_checkout(self):
        with tempfile.TemporaryDirectory() as direct:
            root = Path(direct)
            apk = root / "test.apk"
            with ZipFile(apk, "w") as archive:
                for asset in CORE_ASSETS:
                    contents = f"current version of {asset}".encode()
                    src = root / asset
                    src.parent.mkdir(parents=True, exist_ok=True)
                    src.write_bytes(contents)
                    archive.writestr("assets/flutter_assets/assets/web/"+asset, contents)
            with ZipFile(apk) as archive:
                verify_assets(archive, root)
                (root/"tower-defense.js").write_text("newer than APK")
                with self.assertRaisesRegex(ValueError, "stale packaged bytes"):
                    verify_assets(archive, root)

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
