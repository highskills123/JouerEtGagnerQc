import unittest,re
from android_crossroads_evidence import suggestion,build_target,verify_meters

class CrossroadsEvidence(unittest.TestCase):
    def test_current_mode_side_gold_count_cell(self):
        log=("SS_NATIVE_CROSSROADS_SUGGEST 3 0 11 306 frost 4 5 200 600\n"
             "SS_NATIVE_CROSSROADS_SUGGEST 3 1 11 306 frost 9 8 420 700\n"
             "SS_NATIVE_CROSSROADS_BUILD_TARGET 3 1 11 306 frost 9 8 100 1200\n")
        self.assertEqual(re.search(suggestion(3,1,11,306,"frost"),log).groups(),("9","8","420","700"))
        self.assertIsNone(re.search(suggestion(3,1,11,307,"frost"),log))
        self.assertIsNone(re.search(build_target(3,1,11,306,"frost",4,5),log))
        self.assertEqual(re.search(build_target(3,1,11,306,"frost",9,8),log).groups(),("100","1200"))
    def test_actual_meters_reject_wrong_values(self):
        log=("SS_NATIVE_CROSSROADS_HUD_VALUES wave 4 10 12 833 375\n"
             "SS_NATIVE_CROSSROADS_HUD_VALUES won 8 12 12 1000 1000\n")
        verify_meters(log)
        with self.assertRaises(AssertionError):verify_meters(log.replace("833 375","833 500"))
if __name__=="__main__":unittest.main()
