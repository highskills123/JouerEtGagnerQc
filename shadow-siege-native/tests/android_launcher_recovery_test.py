import unittest
from android_launcher_recovery import close_position
TITLE='<node package="android" text="Pixel Launcher isn\'t responding" />'
CLOSE='<node package="android" text="Close app" resource-id="android:id/aerr_close" bounds="[100,640][600,688]" />'
def fixture(*nodes):return "<hierarchy>"+"".join(nodes)+"</hierarchy>"
class LauncherRecoveryTests(unittest.TestCase):
    def test_exact_system_launcher(self):
        self.assertEqual(close_position(fixture(TITLE,CLOSE)),(350,664))
    def test_never_dismiss_game_or_untrusted_text(self):
        for title in [TITLE.replace("Pixel Launcher","Shadow Siege"),TITLE.replace('package="android"','package="com.shadow.siege"')]:
            self.assertIsNone(close_position(fixture(title,CLOSE)))
        self.assertIsNone(close_position(fixture(TITLE,CLOSE.replace("aerr_close","button1"))))
        self.assertIsNone(close_position(fixture(TITLE,CLOSE,CLOSE)))
        self.assertIsNone(close_position("invalid XML"))
if __name__=="__main__":unittest.main()
