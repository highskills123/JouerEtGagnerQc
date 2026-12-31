import re,unittest
from android_shared_evidence import signal_draw_pattern,pad_target_pattern,last_after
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
class SharedPadEvidence(unittest.TestCase):
    def test_reject_old_overview_and_zoom_local_pixel(self):
        p=pad_target_pattern(0,27,0,0,3,11)
        old="SS_NATIVE_SHARED_PAD_TARGET 0 0 27 build 0 0 3 11 104 599\nSS_NATIVE_TOUCH SHARED_PAD_0 80 818\nSS_NATIVE_SHARED_PAD_TARGET 0 1 27 build 0 0 3 11 80 818\n"
        boundary=len(old)
        self.assertIsNone(last_after(old,p,boundary))
        # A later old zoom report and wrong occupancy cannot satisfy it.
        other="SS_NATIVE_SHARED_PAD_TARGET 0 2 27 build 0 0 3 11 80 818\nSS_NATIVE_SHARED_PAD_TARGET 0 0 27 build 0 1 3 11 104 599\n"
        self.assertIsNone(last_after(old+other,p,boundary))
        fresh="SS_NATIVE_SHARED_PAD_TARGET 0 0 27 build 0 0 3 11 104 599\n"
        self.assertEqual(last_after(old+other+fresh,p,boundary).groups(),("104","599"))
        self.assertIsNone(last_after("rotated",p,boundary))
    def test_exact_wave_and_cell(self):
        p=pad_target_pattern(0,27,2,5,3,11)
        for line in ["SS_NATIVE_SHARED_PAD_TARGET 0 0 27 wave 2 5 3 11 104 599","SS_NATIVE_SHARED_PAD_TARGET 0 0 27 build 2 4 3 11 104 599","SS_NATIVE_SHARED_PAD_TARGET 0 0 27 build 2 5 2 20 80 818"]:
            self.assertIsNone(re.search(p,line))
        self.assertRegex("SS_NATIVE_SHARED_PAD_TARGET 0 0 27 build 2 5 3 11 104 599",p)
if __name__=="__main__":unittest.main()
