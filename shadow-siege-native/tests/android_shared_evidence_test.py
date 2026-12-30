import re,unittest
from android_shared_evidence import signal_draw_pattern
class SharedSignalEvidence(unittest.TestCase):
    def test_actual_values(self):
        p=signal_draw_pattern(0,"help",3)
        self.assertRegex("I/godot: SS_NATIVE_SHARED_SIGNAL_DRAW 0 help 3\n",p)
        self.assertRegex("I/godot: SS_NATIVE_SHARED_SIGNAL_DRAW 0.0 help 3.0\n",p)
    def test_reject_near_misses(self):
        p=signal_draw_pattern(0,"help",3)
        for x in ["SS_NATIVE_SHARED_SIGNAL_STATE 0 help 3 110","SS_NATIVE_SHARED_SIGNAL_DRAW 1 help 3","SS_NATIVE_SHARED_SIGNAL_DRAW 0 hold 3","SS_NATIVE_SHARED_SIGNAL_DRAW 0 help 30","SS_NATIVE_SHARED_SIGNAL_DRAW 0.1 help 3","SS_NATIVE_SHARED_SIGNAL_DRAW 0 help 3.1"]:
            self.assertIsNone(re.search(p,x),x)
    def test_invalid_parameters(self):
        for values in [(4,"help",3),(0,"heal",3),(0,"help",5),(0.0,"help",3)]:
            with self.assertRaises(ValueError):signal_draw_pattern(*values)
if __name__=="__main__":unittest.main()
