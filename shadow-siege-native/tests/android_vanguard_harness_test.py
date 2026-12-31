import re
import base64
import json
import unittest
from android_vanguard_harness import PORTRAIT_MAPS,parse_state,target_pattern,verify_meters,verify_visuals,login_form_pattern,parse_ladder_diagnostic,parse_json_diagnostic

class VanguardEvidenceTests(unittest.TestCase):
    def test_foundry_is_not_an_emerald_relabel(self):
        self.assertEqual(PORTRAIT_MAPS["emerald-stair"],("EMERALD_STAIR",13,17,33))
        self.assertEqual(PORTRAIT_MAPS["obsidian-foundry"],("OBSIDIAN_FOUNDRY",15,19,47))
        p=r"SS_NATIVE_VANGUARD_FOUNDRY_FOCUS 2 (-?\d+) (-?\d+) 600 0 -1\b"
        self.assertEqual(re.search(p,"SS_NATIVE_VANGUARD_FOUNDRY_FOCUS 2 780 1200 600 0 -1").groups(),("780","1200"))
        for bad in ("SS_NATIVE_VANGUARD_FOUNDRY_FOCUS 1 780 1200 600 0 -1","SS_NATIVE_VANGUARD_FOUNDRY_FOCUS 2 780 1200 500 1 12","SS_NATIVE_VANGUARD_FOUNDRY_FOCUS 2 780 1200 600 0 13"):
            self.assertIsNone(re.search(p,bad))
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
    def test_roster_reflow_target(self):
        p=target_pattern("ROSTER_TARGET",1,88,4,1)
        self.assertIsNone(re.search(p,"SS_NATIVE_VANGUARD_ROSTER_TARGET 0 0 4 1 651 1050"))
        self.assertIsNone(re.search(p,"SS_NATIVE_VANGUARD_ROSTER_TARGET 1 88 4 0 651 1016"))
        self.assertEqual(re.search(p,"SS_NATIVE_VANGUARD_ROSTER_TARGET 1 88 4 1 651 1016").groups(),("651","1016"))
    def test_long_ladder_lossless_and_reject_incomplete(self):
        payload={"size":4,"rows":[{"name":"Éclaireur 影 "+str(i),"rating":1000+i} for i in range(30)],"standing":{"position":1}}
        raw=base64.b64encode(json.dumps(payload,ensure_ascii=False).encode()).decode()
        chunks=[raw[i:i+420] for i in range(0,len(raw),420)]
        lines=[f"I/godot : SS_NATIVE_VANGUARD_LADDER_PART 9 {i} {len(chunks)} {part}" for i,part in enumerate(chunks)]
        ending=f"I/godot : SS_NATIVE_VANGUARD_LADDER_END 9 {len(chunks)}"
        log="\n".join(lines+[ending])
        self.assertEqual(parse_ladder_diagnostic(log),payload)
        self.assertIsNone(parse_ladder_diagnostic("\n".join(lines)))
        for invalid in (lines[1:],lines+[lines[0]],lines[:-1]+[lines[-1].replace(chunks[-1],"?")]):
            with self.assertRaises(AssertionError):parse_ladder_diagnostic("\n".join(invalid+[ending]))
    def test_modal_payloads_do_not_mix(self):
        payload={"text":"Éclaireur 影 • "*190}
        raw=base64.b64encode(json.dumps(payload,ensure_ascii=False).encode()).decode()
        chunks=[raw[i:i+420] for i in range(0,len(raw),420)]
        def frame(tag):
            return "\n".join([f"SS_NATIVE_VANGUARD_{tag}_PART 2 {i} {len(chunks)} {part}" for i,part in enumerate(chunks)]+[f"SS_NATIVE_VANGUARD_{tag}_END 2 {len(chunks)}"])
        log=frame("RAID_GUIDE")+"\n"+frame("DEBRIEF")+"\n"+frame("DEFENSE")+"\n"+frame("WARRIOR_STATS")
        self.assertEqual(parse_json_diagnostic(log,"RAID_GUIDE"),payload)
        self.assertEqual(parse_json_diagnostic(log,"DEBRIEF"),payload)
        self.assertEqual(parse_json_diagnostic(log,"DEFENSE"),payload)
        self.assertEqual(parse_json_diagnostic(log,"WARRIOR_STATS"),payload)
        self.assertIsNone(parse_ladder_diagnostic(log))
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
