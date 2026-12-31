"""Regression for exact emulator-only Launcher ANR recovery, never game ANR."""
import unittest
from unittest.mock import patch
from android_login import launcher_close_target, recover_launcher_anr, login

DIALOG=b"""<hierarchy><node package="android" text="Pixel Launcher isn't responding"/><node package="android" text="Close app" enabled="true" bounds="[96,605][620,695]"/><node package="android" text="Wait" enabled="true" bounds="[96,700][620,780]"/></hierarchy>"""

class LauncherRecovery(unittest.TestCase):
    def test_exact_dialog_tap(self):
        self.assertEqual(launcher_close_target(DIALOG),("358","650"))
    def test_game_anr_never_closed(self):
        self.assertIsNone(launcher_close_target(DIALOG.replace(b"Pixel Launcher",b"Shadow Siege")))
    def test_non_system_never_closed(self):
        self.assertIsNone(launcher_close_target(DIALOG.replace(b'package="android"',b'package="com.example"')))
    def test_malformed_or_disabled(self):
        self.assertIsNone(launcher_close_target(b"<bad"))
        self.assertIsNone(launcher_close_target(DIALOG.replace(b'enabled="true"',b'enabled="false"')))
    def test_physical_device_never_inspected(self):
        calls=[]
        def adb(*args):
            calls.append(args);return b"0"
        self.assertFalse(recover_launcher_anr(adb))
        self.assertTrue(all(args[1]=="getprop" for args in calls))
    def test_emulator_exact_click(self):
        calls=[]
        def adb(*args):
            calls.append(args)
            if args[1]=="getprop":return b"1"
            if args[1]=="cat":return DIALOG
            return b""
        with patch("android_login.time.sleep"):
            self.assertTrue(recover_launcher_anr(adb))
        self.assertIn(("shell","input","tap","358","650"),calls)

    def test_login_requires_native_marker_even_after_recovery(self):
        taps=[]
        waits=[]
        class Match:
            def groups(self):return ("100","200")
        def wait(pattern,timeout=90):
            waits.append(pattern)
            if "RANKED_PVP" in pattern and sum("RANKED_PVP" in p for p in waits)==1:
                raise AssertionError("initial blocked menu")
            return Match()
        def adb(*args):return b""
        with patch("android_login.recover_launcher_anr",return_value=True) as recover:
            login(adb,wait,taps.append,"Android Team")
        self.assertEqual(taps,["MODES","MODES","RANKED_PVP","PVP_NAME"])
        recover.assert_called_once()
        self.assertEqual(waits[-1],"SS_NATIVE_PVP_PROFILE 1000 BRONZE")
    def test_no_recovery_does_not_fake_native_menu(self):
        taps=[]
        def fail(*args,**kwargs):raise AssertionError("not visible")
        with patch("android_login.recover_launcher_anr",return_value=False):
            with self.assertRaises(AssertionError):login(lambda *args:b"",fail,taps.append,"Android Team")
        self.assertEqual(taps,["MODES"])


class LauncherGuardRegression(unittest.TestCase):
    def test_guard_requires_confirmed_system_and_enabled_button(self):
        from android_launcher_guard import launcher_close_target as target
        self.assertEqual(target(DIALOG),("358","650"))
        for invalid in (DIALOG.replace(b"Pixel Launcher",b"Shadow Siege"),DIALOG.replace(b'package="android"',b'package="example.game"'),DIALOG.replace(b'enabled="true"',b'enabled="false"'),b"<bad"):
            self.assertIsNone(target(invalid))
    def test_guard_never_inspects_physical_device(self):
        from android_launcher_guard import dismiss_pixel_launcher_only
        with patch("android_launcher_guard.subprocess.check_output",return_value=b"0") as output, patch("android_launcher_guard.subprocess.run") as run:
            self.assertFalse(dismiss_pixel_launcher_only())
            self.assertEqual(output.call_count,2)
            run.assert_not_called()
    def test_guard_does_not_fake_expected_native_marker(self):
        from android_launcher_guard import tap_then_native_marker
        taps=[]; waits=[]
        def wait(pattern,timeout=90):
            waits.append((pattern,timeout))
            if len(waits)==1:raise AssertionError("blocked")
            return "native marker"
        with patch("android_launcher_guard.dismiss_pixel_launcher_only",return_value=True),patch("android_launcher_guard.time.sleep"):
            self.assertEqual(tap_then_native_marker(taps.append,wait,"ARMORY","GUARDIAN_GUIDE"),"native marker")
        self.assertEqual(taps,["ARMORY","ARMORY"])
        self.assertEqual(waits,[("GUARDIAN_GUIDE",12),("GUARDIAN_GUIDE",90)])
        taps=[]
        with patch("android_launcher_guard.dismiss_pixel_launcher_only",return_value=False):
            with self.assertRaises(AssertionError):
                tap_then_native_marker(taps.append,lambda *a,**k:(_ for _ in ()).throw(AssertionError("missing")),"ARMORY","GUARDIAN_GUIDE")
        self.assertEqual(taps,["ARMORY"])

if __name__=="__main__":unittest.main()
