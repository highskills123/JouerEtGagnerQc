import re
import unittest
from android_vanguard_harness import parse_state,target_pattern,verify_meters

class VanguardEvidenceTests(unittest.TestCase):
    def test_latest_state_and_command_availability(self):
        old="SS_NATIVE_VANGUARD_STATE private 4 0 0 build build 2 500 220 1 4 false 8 ranger 0 false:true"
        new="SS_NATIVE_VANGUARD_STATE private 4 0 0 build build 2 375 220 1 5 false 8 ranger 0 true:false"
        result=parse_state(old+"\n"+new)
        self.assertEqual((result["gold"],result["owned"],result["raids"],result["available"]),(375,5,True,False))
    def test_reflow_and_stale_targets(self):
        p=target_pattern("READY_TARGET",5,200,110,8,1)
        self.assertIsNone(re.search(p,"SS_NATIVE_VANGUARD_READY_TARGET 4 200 110 8 1 40 80"))
        self.assertIsNone(re.search(p,"SS_NATIVE_VANGUARD_READY_TARGET 5 300 110 8 1 40 80"))
        self.assertEqual(re.search(p,"SS_NATIVE_VANGUARD_READY_TARGET 5 200 110 8 1 42 87").groups(),("42","87"))
    def test_meters(self):
        log="SS_NATIVE_VANGUARD_HUD_VALUES wave 2 39 40 975 167\nSS_NATIVE_VANGUARD_HUD_VALUES won 6 40 40 1000 1000"
        verify_meters(log,4)
        with self.assertRaises(AssertionError):verify_meters(log.replace("975","1000"),4)
    def test_raid_bool_keys(self):
        p=target_pattern("RAIDS_TARGET",1,200,4,110,False)
        self.assertIsNone(re.search(p,"SS_NATIVE_VANGUARD_RAIDS_TARGET 1 200 4 110 true 30 40"))
        self.assertEqual(re.search(p,"SS_NATIVE_VANGUARD_RAIDS_TARGET 1 200 4 110 false 30 40").groups(),("30","40"))
if __name__=="__main__":unittest.main()
