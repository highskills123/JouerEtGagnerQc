import re
import unittest
from android_vanguard_harness import parse_state,target_pattern,verify_meters,verify_visuals,login_form_pattern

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
    def test_login_requires_current_connected_full_name_and_focus(self):
        pattern=login_form_pattern(15,False)
        for line in ("SS_NATIVE_VANGUARD_LOGIN_FORM false 15 false 100 200","SS_NATIVE_VANGUARD_LOGIN_FORM true 14 false 100 200","SS_NATIVE_VANGUARD_LOGIN_FORM true 15 true 100 200"):
            self.assertIsNone(re.search(pattern,line))
        self.assertEqual(re.search(pattern,"SS_NATIVE_VANGUARD_LOGIN_FORM true 15 false 534 833").groups(),("false","534","833"))
    def test_visual_gate_requires_exact_role_atlas_and_pose(self):
        rows=[]
        for role in ("bulwark","ranger","arcanist","vanguard"):
            for mode,pose,index in (("idle",-1,0),("walk",0,1),("attack",2,7)):
                rows.append(f"SS_NATIVE_VANGUARD_ATLAS_DRAW {role} {mode} {pose} res://assets/vanguard-{role}-atlas.webp {index%3*512} {index//3*512} 512 512")
        rows += ["SS_NATIVE_SHARED_DRAW_ARROW spirit","SS_NATIVE_SHARED_DRAW_ARROW frost","SS_NATIVE_VANGUARD_THREAT RAID W2","SS_NATIVE_VANGUARD_THREAT BOSS G1"]
        rows += ["SS_NATIVE_SFX_PLAY "+name+" 1.0 true" for name in ("blade","arrow","spell","place")]
        rows += ["SS_NATIVE_VANGUARD_RELEASE 1 ranger 2 2","SS_NATIVE_VANGUARD_IMPACT 1 ranger 2","SS_NATIVE_VANGUARD_RELEASE 2 arcanist 2 3","SS_NATIVE_VANGUARD_IMPACT 2 arcanist 3","SS_NATIVE_VANGUARD_MELEE_IMPACT 3 vanguard 4","SS_NATIVE_VANGUARD_MELEE_IMPACT 4 bulwark 5"]
        log="\n".join(rows);verify_visuals(log,"offline")
        with self.assertRaises(AssertionError):verify_visuals(log.replace("vanguard-ranger-atlas.webp","vanguard-bulwark-atlas.webp"),"offline")
        with self.assertRaises(AssertionError):verify_visuals(log.replace("RELEASE 1 ranger 2","RELEASE 1 ranger 0"),"offline")
    def test_raid_bool_keys(self):
        p=target_pattern("RAIDS_TARGET",1,200,4,110,False)
        self.assertIsNone(re.search(p,"SS_NATIVE_VANGUARD_RAIDS_TARGET 1 200 4 110 true 30 40"))
        self.assertEqual(re.search(p,"SS_NATIVE_VANGUARD_RAIDS_TARGET 1 200 4 110 false 30 40").groups(),("30","40"))
if __name__=="__main__":unittest.main()
