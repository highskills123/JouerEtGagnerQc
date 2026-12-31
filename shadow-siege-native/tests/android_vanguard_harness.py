"""Real installed touch fixture; the local server and peers are independent processes."""
import atexit
import base64
import json
import os
import re
import subprocess
import tempfile
import time
from pathlib import Path

STATE = re.compile(r"SS_NATIVE_VANGUARD_STATE (offline|private|ranked) (\d+) (\d+) (\d+) (\w+) (\w+) (\d+) (\d+) (\d+) (\d+) (\d+) (true|false) (-?\d+) (\w+) (\d+) (true|false):(true|false)\b")
FIELDS = "mode size team seat phase board_phase wave gold embers workers owned ready slot role gate raids available".split()
COSTS = {"bulwark":155,"ranger":125,"arcanist":145,"vanguard":100}
PORTRAIT_MAPS={"emerald-stair":("EMERALD_STAIR",13,17,33),"obsidian-foundry":("OBSIDIAN_FOUNDRY",15,19,47)}

def parse_state(line):
    rows=list(STATE.finditer(line))
    if not rows:return {}
    return {k: (int(v) if v.lstrip("-").isdigit() else (v=="true" if v in ("true","false") else v))
            for k,v in zip(FIELDS,rows[-1].groups())}

def target_pattern(kind,*fields):
    def token(v):return str(v).lower() if isinstance(v,bool) else re.escape(str(v))
    return r"SS_NATIVE_VANGUARD_"+kind+" "+" ".join(map(token,fields))+r" (\d+) (\d+)\b"

def login_form_pattern(length,focused=None):
    focus="true|false" if focused is None else ("true" if focused else "false")
    return rf"SS_NATIVE_VANGUARD_LOGIN_FORM true {int(length)} ({focus}) (\d+) (\d+)\b"

def parse_json_diagnostic(log,tag):
    """Reassemble the newest complete accepted modal payload without truncation."""
    assert tag in ("LADDER","RAID_GUIDE","DEBRIEF","SQUAD","DEFENSE","WARRIOR_STATS")
    ends=list(re.finditer(rf"SS_NATIVE_VANGUARD_{tag}_END (\d+) (\d+)\b",log))
    if not ends:return None
    end=ends[-1]
    sequence,total=map(int,end.groups())
    assert 0<total<=256
    parts={}
    for row in re.finditer(rf"SS_NATIVE_VANGUARD_{tag}_PART (\d+) (\d+) (\d+) ([A-Za-z0-9+/=]+)[ \t]*$",log[:end.start()],re.MULTILINE):
        seq,index,count=map(int,row.groups()[:3])
        if seq!=sequence:continue
        assert count==total and 0<=index<total and index not in parts
        parts[index]=row.group(4)
    assert set(parts)==set(range(total))
    return json.loads(base64.b64decode("".join(parts[i] for i in range(total)),validate=True).decode("utf-8"))

def parse_ladder_diagnostic(log):return parse_json_diagnostic(log,"LADDER")

def verify_meters(log,size):
    rows=re.findall(r"SS_NATIVE_VANGUARD_HUD_VALUES (\w+) (\d+) (\d+) (\d+) (\d+) (\d+)\b",log)
    assert rows
    for phase,wave,lives,maximum,lm,wm in rows:
        w,lives,maximum,lm,wm=map(int,(wave,lives,maximum,lm,wm))
        assert maximum==size*10 and 0<=lives<=maximum
        assert abs(lm-round(1000*lives/maximum))<=1
        assert abs(wm-round(1000*max(0,w-int(phase in ("wave","lost")))/6))<=1
    assert any(phase=="won" and int(wave)==6 and int(wm)==1000 for phase,wave,lives,maximum,lm,wm in rows)

def verify_visuals(log,mode):
    rows=re.findall(r"SS_NATIVE_VANGUARD_ATLAS_DRAW (vanguard|bulwark|ranger|arcanist) (idle|walk|attack|fallen) (-?\d+) (res://assets/vanguard-\w+-atlas.webp) (\d+) (\d+) 512 512\b",log)
    seen={}
    for role,pose_mode,pose,path,x,y in rows:
        assert path==f"res://assets/vanguard-{role}-atlas.webp"
        pose=int(pose);index=1+pose if pose_mode=="walk" else (5+pose if pose_mode=="attack" else 0)
        assert (int(x),int(y))==(index%3*512,index//3*512)
        seen.setdefault(role,set()).add(pose_mode)
    assert all({"idle","walk","attack"}<=seen.get(role,set()) for role in COSTS),seen
    assert re.search(r"SS_NATIVE_SHARED_DRAW_ARROW spirit\b",log) and re.search(r"SS_NATIVE_SHARED_DRAW_ARROW frost\b",log)
    assert re.search(r"SS_NATIVE_VANGUARD_THREAT .*RAID",log) and re.search(r"SS_NATIVE_VANGUARD_THREAT .*BOSS",log)
    for family in ("blade","arrow","spell","place"):
        assert re.search(r"SS_NATIVE_SFX_PLAY "+family+r" ",log),family
    if mode=="offline":
        release=re.findall(r"SS_NATIVE_VANGUARD_RELEASE (\d+) (ranger|arcanist) (\d+) (\d+)",log)
        impacts=set(re.findall(r"SS_NATIVE_VANGUARD_IMPACT (\d+) (ranger|arcanist) (\d+)",log))
        assert release and all(pose=="2" for _,_,pose,_ in release)
        assert {role for unit,role,pose,target in release if (unit,role,target) in impacts}=={"ranger","arcanist"}
        assert re.search(r"SS_NATIVE_VANGUARD_MELEE_IMPACT \d+ vanguard \d+",log) and re.search(r"SS_NATIVE_VANGUARD_MELEE_IMPACT \d+ bulwark \d+",log)

class Fixture:
    def __init__(self,package,out,mode,size,expected_art,verify_art=False,variant="classic",new_layout=False,verify_tactics=False,verify_team_ping=False,verify_guide=False,verify_debrief=False,difficulty="standard",verify_forecast=False,verify_squad_cards=False,verify_warrior_stats=False,verify_full_map_builder=False):
        self.package,self.out,self.mode,self.size,self.expected_art=package,Path(out),mode,size,expected_art
        self.out.mkdir(exist_ok=True);self.verify_art=verify_art;self.variant=variant;self.new_layout=new_layout;self.verify_tactics=verify_tactics
        self.peer=None;self.video=None;self.signal_proof=None
        self.verify_team_ping=verify_team_ping;self.verify_guide=verify_guide;self.verify_debrief=verify_debrief;self.difficulty=difficulty;self.verify_forecast=verify_forecast;self.verify_squad_cards=verify_squad_cards;self.verify_warrior_stats=verify_warrior_stats;self.verify_full_map_builder=verify_full_map_builder
        atexit.register(self.diag)
    @staticmethod
    def adb(*args):
        return subprocess.check_output(["adb",*map(str,args)])
    def logs(self):return self.adb("logcat","-d","-v","brief").decode(errors="replace")
    def wait(self,pattern,timeout=180,after=0):
        end=time.monotonic()+timeout
        while time.monotonic()<end:
            rows=list(re.finditer(pattern,self.logs()[after:]))
            if rows:return rows[-1]
            time.sleep(.18)
        raise AssertionError("Missing Vanguard evidence: "+pattern)
    def state(self,timeout=180,**expected):
        end=time.monotonic()+timeout
        while time.monotonic()<end:
            row=parse_state(self.logs())
            if row and all(row.get(k)==v for k,v in expected.items()):return row
            time.sleep(.18)
        raise AssertionError(f"State {expected} not reached; last {row}")
    def press(self,pattern,after=0):
        m=self.wait(pattern,after=after)
        self.adb("shell","input","tap",*m.groups())
        time.sleep(.18)
    def control(self,name,after=0):
        self.press(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)\b",after)
    def keyed(self,kind,*fields,after=0):
        current=list(STATE.finditer(self.logs()))
        if current:after=max(after,current[-1].start())
        self.press(target_pattern(kind,*fields),after)
    def shot(self,name):
        time.sleep(.35);(self.out/(name+".png")).write_bytes(self.adb("exec-out","screencap","-p"))
    def diag(self):
        try:
            (self.out/"final-logcat.txt").write_text(self.logs());self.shot("99-final-screen")
        except Exception as e:print(e)
        if self.peer and self.peer.poll() is None:self.peer.terminate()
        if self.video and self.video.poll() is None:self.video.terminate()
    def launch(self):
        a=self.adb
        assert a("shell","getprop","ro.kernel.qemu").strip()==b"1" or a("shell","getprop","ro.boot.qemu").strip()==b"1"
        a("shell","am","force-stop",self.package);assert b"Success" in a("shell","pm","clear",self.package)
        subprocess.run(["adb","logcat","-G","16M"],check=False)
        a("logcat","-c")
        assert b"Status: ok" in a("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",self.package+"/com.godot.game.GodotAppLauncher")
        self.control("MODES")
        if self.variant=="obsidian-foundry":
            self.wait(r"SS_NATIVE_MODE_EXTRAS false")
            self.wait(r"SS_NATIVE_TOUCH LEGION_DIRECT (\d+) (\d+)")
            self.shot("00-mode-hub-direct-legion")
            self.control("CUSTOM_GAMES");self.control("CUSTOM_VANGUARD")
        else:
            for name in ["CUSTOM_GAMES","CUSTOM_VANGUARD"]:self.control(name)
        if self.mode in ("private","ranked"):
            after=len(self.logs());self.control("VANGUARD_PRIVATE");self.control("VANGUARD_CONNECT",after)
            connected=self.wait("SS_NATIVE_VANGUARD_NETWORK_STATUS true false false")
            self.control("VANGUARD_NAME",connected.end());a("shell","input","text","AndroidVanguard")
            target=self.wait(login_form_pattern(15),after=connected.end())
            if target.group(1)=="true":
                after_enter=len(self.logs());a("shell","input","keyevent","KEYCODE_ENTER")
                target=self.wait(login_form_pattern(15,False),after=after_enter)
            a("shell","input","tap",target.group(2),target.group(3))
            authenticated=self.wait("SS_NATIVE_VANGUARD_NETWORK_STATUS true true true")
            after=authenticated.end()
            if self.new_layout:
                after_size=len(self.logs());self.control("VANGUARD_SIZE_"+str(self.size),after)
                self.wait(fr"SS_NATIVE_VANGUARD_NETWORK_MAP {self.size} classic ",after=after_size)
                after=after_size
                if self.variant!="classic":
                    map_control,w,h,cells=PORTRAIT_MAPS[self.variant]
                    after=len(self.logs());self.control("VANGUARD_MAP_"+map_control)
                    self.wait(fr"SS_NATIVE_VANGUARD_NETWORK_MAP 1 {self.variant} {w} {h} {cells}\b",after=after)
            else:self.control("VANGUARD_SIZE_"+str(self.size),after)
            if self.mode=="ranked":
                after=len(self.logs())
                self.control("VANGUARD_RANKED")
                self.wait(fr"SS_NATIVE_VANGUARD_RANKED_SELECTION true {self.size} false",after=after)
                self.shot("00a-genuine-ranked-selection")
                self.control("VANGUARD_JOIN",after)
                self.wait(fr"SS_NATIVE_VANGUARD_RANKED_SELECTION true {self.size} true")
            else:
                self.control("VANGUARD_TEAM_0",after);self.control("VANGUARD_JOIN",after)
                self.wait(fr"SS_NATIVE_VANGUARD_NETWORK_STATUS true true true {self.size} 0 VANGUARD")
            self.peer_data=tempfile.TemporaryDirectory()
            env=dict(os.environ,**{k:self.peer_data.name for k in ("XDG_DATA_HOME","XDG_CACHE_HOME","XDG_CONFIG_HOME")})
            with (self.out/"independent-peers.log").open("w") as f:
                self.peer=subprocess.Popen(["godot","--headless","--path","shadow-siege-native","--script","res://pvp/vanguard_dev_peers.gd","--",str(self.size),"VANGUARD","9084"]+([self.variant] if self.variant!="classic" else [])+(["--ranked-lab"] if self.mode=="ranked" else []),stdout=f,stderr=subprocess.STDOUT,env=env)
        else:
            after=0
            if self.new_layout:
                after=len(self.logs());self.control("VANGUARD_SIZE_"+str(self.size))
                self.wait(fr"SS_NATIVE_VANGUARD_PREVIEW {self.size} classic ",after=after)
                if self.variant!="classic":
                    map_control,w,h,cells=PORTRAIT_MAPS[self.variant]
                    after=len(self.logs());self.control("VANGUARD_MAP_"+map_control)
                    self.wait(fr"SS_NATIVE_VANGUARD_PREVIEW 1 {self.variant} {w} {h} {cells}\b",after=after)
            else:self.control("VANGUARD_SIZE_"+str(self.size))
            if self.difficulty=="veteran":
                after=len(self.logs());self.control("VANGUARD_AI_VETERAN")
                self.wait("SS_NATIVE_VANGUARD_AI_POLICY veteran",after=after)
            self.control("VANGUARD_PLAY",after)
        extent="%d %d"%PORTRAIT_MAPS[self.variant][1:3] if self.variant!="classic" else ("21 13" if self.size==1 else "27 27")
        self.wait(fr"SS_NATIVE_VANGUARD_START {self.mode} {self.size} {extent}\b")
        self.wait(re.escape(self.expected_art));self.state(mode=self.mode,size=self.size,phase="build",wave=0,gold=600,owned=0,available=True)
        self.shot("00-original-arena")
        if self.verify_full_map_builder:self.full_map_builder_proof()
        if self.variant=="obsidian-foundry":self.foundry_camera_proof()
        if self.verify_tactics:
            after=len(self.logs());self.control("VANGUARD_MINIMAP")
            self.wait(r"SS_NATIVE_VANGUARD_CAMERA 0 true",after=after)
            self.press(fr"SS_NATIVE_VANGUARD_MAP_GATE {self.size-1} (\d+) (\d+)\b",after=after)
            self.wait(r"SS_NATIVE_VANGUARD_CAMERA 1 true",after=after)
            self.shot("00b-real-camera-minimap")
            after=len(self.logs());a("shell","input","keyevent","KEYCODE_BACK")
            self.wait(r"SS_NATIVE_VANGUARD_CAMERA 0 false",after=after)
            self.state(wave=0,gold=600,owned=0,available=True)
    def full_map_builder_proof(self):
        s=self.state(wave=0,gold=600,owned=0,available=True)
        self.wait(fr"SS_NATIVE_VANGUARD_BUILDER_DRAW 0 4 {s['seat']} res://assets/vanguard-builder-atlas.webp")
        before=self.wait(r"SS_NATIVE_VANGUARD_FULL_MAP false (\d+) (\d+) 600 0 -1\b")
        height=int(before.group(2))
        after=len(self.logs());self.control("VANGUARD_FULL_MAP")
        expanded=self.wait(r"SS_NATIVE_VANGUARD_FULL_MAP true (\d+) (\d+) 600 0 -1\b",after=after)
        assert int(expanded.group(2))>height+160
        target=self.wait(r"SS_NATIVE_VANGUARD_OVERVIEW_SWIPE (\d+) (\d+) (\d+) (\d+)\b",after=after)
        swipe=len(self.logs());self.adb("shell","input","swipe",*target.groups(),450)
        self.wait(r"SS_NATIVE_VANGUARD_CAMERA 1 false",after=swipe)
        self.shot("00e-expanded-field-real-overview-swipe")
        close=len(self.logs());self.control("VANGUARD_FULL_MAP",after)
        returned=self.wait(r"SS_NATIVE_VANGUARD_FULL_MAP false (\d+) (\d+) 600 0 -1\b",after=close)
        assert abs(int(returned.group(2))-height)<=2
        back=len(self.logs());self.adb("shell","input","keyevent","KEYCODE_BACK")
        self.wait(r"SS_NATIVE_VANGUARD_CAMERA 0 false",after=back)
        self.state(wave=0,gold=600,owned=0,slot=-1,available=True)
        (self.out/"expanded-field.txt").write_text(f"Real overview swipe auto-zoom. Normal {height}px; expanded {expanded.group(2)}px; controls restored; no selection or spend.\n")
    def foundry_camera_proof(self):
        self.wait(r"SS_NATIVE_VANGUARD_FOUNDRY_VENTS 6 130\b")
        s=self.state(wave=0,gold=600,owned=0,available=True)
        for level in (1,2):
            after=len(self.logs());self.control("VANGUARD_ZOOM")
            self.wait(fr"SS_NATIVE_VANGUARD_CAMERA {level} false",after=after)
        before=self.wait(r"SS_NATIVE_VANGUARD_FOUNDRY_FOCUS 2 (-?\d+) (-?\d+) 600 0 -1\b",after=after)
        before_xy=tuple(map(int,before.groups()))
        target=self.wait(r"SS_NATIVE_VANGUARD_FOUNDRY_PAN_TARGET (\d+) (\d+) (\d+) (\d+)\b",after=after)
        after=len(self.logs());self.adb("shell","input","swipe",*target.groups(),450)
        m=self.wait(r"SS_NATIVE_VANGUARD_FOUNDRY_FOCUS 2 (-?\d+) (-?\d+) 600 0 -1\b",after=after)
        assert tuple(map(int,m.groups()))!=before_xy
        self.shot("00d-real-foundry-panned-camera")
        back=len(self.logs());self.adb("shell","input","keyevent","KEYCODE_BACK")
        self.wait(r"SS_NATIVE_VANGUARD_CAMERA 0 false",after=back)
        self.wait(r"SS_NATIVE_VANGUARD_FOUNDRY_FOCUS 0 -?\d+ -?\d+ 600 0 -1\b",after=back)
        assert self.state(wave=0,gold=600,owned=0,slot=s["slot"],available=True)
        (self.out/"foundry-camera.txt").write_text(f"Real swipe at zoom 2: focus {before_xy} -> {tuple(map(int,m.groups()))}; no selection or spend; Back restores overview.\n")
    def recruit(self,s,slot,role):
        w,g,n=s["wave"],s["gold"],s["owned"]
        if s["role"]!=role:
            self.keyed("ROLE_TARGET",w,g,n,role)
            s=self.state(wave=w,gold=g,owned=n,role=role,available=True)
        if s["slot"]!=slot:
            after=len(self.logs());self.keyed("SLOT",w,g,n,slot)
            s=self.state(wave=w,gold=g,owned=n,slot=slot,role=role,available=True)
        else:after=0
        if self.verify_tactics and w==0 and n==0:
            self.wait(fr"SS_NATIVE_VANGUARD_FORMATION_PREVIEW {role} {slot} ")
            self.shot("00c-real-initial-formation-reach")
        self.keyed("RECRUIT_TARGET",w,g,n,role,slot,after=after)
        result=self.state(wave=w,gold=g-COSTS[role],owned=n+1,available=True)
        if self.verify_full_map_builder and w==0 and n==0:
            self.wait(fr"SS_NATIVE_VANGUARD_BUILDER_DRAW 3 {slot} {s['seat']} res://assets/vanguard-builder-atlas.webp",after=after)
            self.shot("01b-real-builder-accepted-recruit")
        return result
    def toggle_raids(self,s):
        self.keyed("RAIDS_TARGET",s["wave"],s["gold"],s["owned"],s["embers"],s["raids"])
        return self.state(wave=s["wave"],gold=s["gold"],embers=s["embers"],raids=not s["raids"],available=True)
    def squad_proof(self,s):
        after=len(self.logs());self.control("VANGUARD_SQUAD")
        self.wait(r"SS_NATIVE_VANGUARD_SQUAD_END \d+ \d+",after=after)
        summary=parse_json_diagnostic(self.logs()[after:],"SQUAD")["text"]
        assert f"GATE {self.size}" in summary and "YOUR SHARED SHRINE" in summary and "4/4 warriors alive" in summary
        assert "Only your team's accepted formation" in summary and "base queued" in summary
        if self.verify_squad_cards:
            self.wait(fr"SS_NATIVE_VANGUARD_SQUAD_CARDS {self.size} {self.size}\b",after=after)
        self.shot("01b-native-squad-overview")
        self.control("VANGUARD_SQUAD_GATE_"+str(self.size-1),after)
        self.wait(fr"SS_NATIVE_VANGUARD_SQUAD_FOCUS {self.size-1} 1",after=after)
        if self.verify_squad_cards:
            self.wait(fr"SS_NATIVE_VANGUARD_SQUAD_FOCUS_SETTLED {self.size-1} 1",after=after)
        self.shot("01c-native-squad-gate-focus")
        back=len(self.logs());self.adb("shell","input","keyevent","KEYCODE_BACK")
        self.wait(r"SS_NATIVE_VANGUARD_CAMERA 0 false",after=back)
        self.state(wave=s["wave"],gold=s["gold"],embers=s["embers"],owned=s["owned"],slot=s["slot"],available=True)
        (self.out/"squad-overview.txt").write_text(summary)
    def team_ping_proof(self):
        state=self.state(available=True)
        side,seat=int(state["team"]),int(state["seat"])
        after=len(self.logs());self.control("VANGUARD_TEAM_PING")
        selected=int(self.wait(r"SS_NATIVE_VANGUARD_TEAM_SIGNAL_PICKER (\d+)",after=after).group(1))
        while selected!=self.size-1:
            after=len(self.logs());self.control("VANGUARD_PING_GATE")
            selected=int(self.wait(r"SS_NATIVE_VANGUARD_TEAM_SIGNAL_PICKER (\d+)",after=after).group(1))
        self.control("VANGUARD_PING_HELP")
        self.wait(fr"SS_NATIVE_SHARED_SIGNAL_DRAW {seat} help {self.size-1}")
        self.signal_proof=(side,seat,self.size-1)
        self.shot("02b-real-team-signal")
    def warrior_stats_proof(self,s):
        assert s["wave"]==0 and s["slot"]==12 and s["role"]=="vanguard" and s["gold"]==15
        after=len(self.logs())
        self.keyed("WARRIOR_STATS_TARGET",s["wave"],s["gold"],s["owned"],s["slot"],s["role"])
        self.wait(r"SS_NATIVE_VANGUARD_WARRIOR_STATS_END \d+ \d+",after=after)
        data=parse_json_diagnostic(self.logs()[after:],"WARRIOR_STATS")
        summary=data["text"]
        assert data["role"]=="vanguard" and data["portrait"]=="res://assets/vanguard-vanguard-atlas.webp"
        assert "VANGUARD  •  TIER 1 → 2" in summary
        assert "MAX HP   280  →  448" in summary and "ATTACK   29  →  44.66" in summary
        assert "NEXT FORGE   120 GOLD" in summary and "105 MORE NEEDED" in summary
        assert "Preview only. No gold spent" in summary
        geometry=self.wait(r"SS_NATIVE_VANGUARD_MODAL_SCROLL_WINDOW WARRIOR_STATS (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)",after=after)
        assert 0<int(geometry.group(6))<=int(geometry.group(7))
        self.wait(r"SS_NATIVE_TOUCH VANGUARD_WARRIOR_STATS_CLOSE (\d+) (\d+)\b",after=after)
        self.shot("01a-real-warrior-forge-comparison")
        close_start=len(self.logs());self.control("VANGUARD_WARRIOR_STATS_CLOSE",after)
        self.wait(rf"SS_NATIVE_VANGUARD_WARRIOR_STATS_CLOSED {s['wave']} {s['gold']} {s['embers']} {s['owned']} {s['slot']}\b",after=close_start)
        self.state(wave=s["wave"],gold=s["gold"],embers=s["embers"],owned=s["owned"],slot=s["slot"],available=True)
        (self.out/"warrior-stats.txt").write_text(summary)
    def raid_guide_proof(self,s):
        after=len(self.logs());self.control("VANGUARD_RAID_GUIDE")
        self.wait(r"SS_NATIVE_VANGUARD_RAID_GUIDE_END \d+ \d+",after=after)
        guide=parse_json_diagnostic(self.logs()[after:],"RAID_GUIDE")["text"]
        assert "ONI • 110E" in guide and "SHAMAN • 185E" in guide
        assert f"READY • {s['embers']-110} E left • 16G/clear after" in guide
        self.shot("03a-exact-raid-intel")
        geometry=self.wait(r"SS_NATIVE_VANGUARD_MODAL_SCROLL_WINDOW RAID_GUIDE (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)",after=after)
        x1,y1,x2,y2,extent,body_width,viewport_width=map(int,geometry.groups())
        assert 0<body_width<=viewport_width and y1>y2
        if extent>0:
            start=len(self.logs());self.adb("shell","input","swipe",x1,y1,x2,y2,450)
            value=int(self.wait(r"SS_NATIVE_VANGUARD_MODAL_SCROLL_VALUE RAID_GUIDE ([1-9]\d*)",after=start).group(1))
            assert 0<value<=extent
            self.shot("03b-native-guide-scrolled")
        if self.verify_forecast:
            tab_start=len(self.logs());self.control("VANGUARD_DEFENSE_TAB",after)
            self.wait(r"SS_NATIVE_VANGUARD_DEFENSE_END \d+ \d+",after=tab_start)
            forecast=parse_json_diagnostic(self.logs()[tab_start:],"DEFENSE")["text"]
            assert "BASE WAVE 2/6" in forecast and "5 enemies per gate" in forecast
            assert f"{self.size*5} across your team" in forecast and "1 × ONI" in forecast and "1 × SHAMAN" in forecast
            assert "Rival raids are extra" in forecast and "BOSS WAVE" not in forecast
            self.shot("03c-real-defense-forecast")
            restore_start=len(self.logs());self.control("VANGUARD_DEFENSE_TAB",tab_start)
            self.wait(r"SS_NATIVE_VANGUARD_RAID_GUIDE_END \d+ \d+",after=restore_start)
            assert parse_json_diagnostic(self.logs()[restore_start:],"RAID_GUIDE")["text"]==guide
            after=restore_start
            (self.out/"defense-forecast.txt").write_text(forecast)
        self.control("VANGUARD_RAID_GUIDE_CLOSE",after)
        self.state(wave=s["wave"],gold=s["gold"],embers=s["embers"],owned=s["owned"],available=True)
        (self.out/"raid-guide.txt").write_text(guide)
    def match_debrief_proof(self,result,receipt=None):
        after=len(self.logs());self.control("VANGUARD_DEBRIEF")
        self.wait(r"SS_NATIVE_VANGUARD_DEBRIEF_END \d+ \d+",after=after)
        data=parse_json_diagnostic(self.logs()[after:],"DEBRIEF")
        summary=data["text"]
        assert "SHADOW SIEGE" in summary and "Active battle" in summary and "Raids" in summary
        if receipt is not None:assert f"{int(receipt['delta']):+d} RP → {int(receipt['profile']['rating'])} RP" in summary
        if self.mode=="offline" and self.difficulty=="veteran":assert "OFFLINE VETERAN" in summary
        self.shot("04b-native-shareable-result")
        self.control("VANGUARD_DEBRIEF_COPY",after)
        self.wait(r"SS_NATIVE_VANGUARD_DEBRIEF_COPIED",after=after)
        self.control("VANGUARD_DEBRIEF_CLOSE",after)
        (self.out/"shareable-result.txt").write_text(summary)
    def ready(self,s):
        self.keyed("READY_TARGET",s["wave"],s["gold"],s["embers"],s["owned"],s["workers"])
    def run(self):
        self.launch()
        s=self.state(wave=0,gold=600,owned=0,available=True)
        initial=[(34,"bulwark"),(36,"ranger"),(38,"arcanist"),(40,"vanguard")] if self.variant=="obsidian-foundry" else [(6,"bulwark"),(8,"ranger"),(10,"arcanist"),(12,"vanguard")]
        for slot,role in initial:s=self.recruit(s,slot,role)
        assert s["gold"]==75
        self.keyed("WORKER_TARGET",0,75,0,s["embers"]);s=self.state(wave=0,gold=15,workers=1,owned=4,available=True)
        self.shot("01-paid-mobile-warriors-and-worker")
        if self.verify_warrior_stats:self.warrior_stats_proof(s)
        if self.verify_team_ping:self.squad_proof(s)
        path="/sdcard/vanguard-combat.mp4"
        self.video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        self.ready(s)
        self.state(wave=1,phase="wave")
        self.wait(r"SS_NATIVE_VANGUARD_FIGHTER_DRAW \d+ \d+ \w+ (walk|move|march) \d+") # actual walking
        self.wait(r"SS_NATIVE_VANGUARD_FIGHTER_DRAW \d+ \d+ \w+ attack \d+")
        self.shot("02-real-automatic-combat")
        if self.verify_team_ping:self.team_ping_proof()
        sent=0
        for w in range(1,6):
            s=self.state(wave=w,phase="build",board_phase="build",ready=False,available=True)
            if self.verify_guide and w==1:self.raid_guide_proof(s)
            if s["embers"]>=110:
                s=self.toggle_raids(s)
                while s["gate"]!=self.size-1:
                    self.keyed("GATE_TARGET",w,s["embers"],s["gate"])
                    s=self.state(wave=w,gate=(s["gate"]+1)%self.size,available=True)
                self.keyed("SEND_TARGET",w,s["embers"],s["gate"],"armor")
                s=self.state(wave=w,embers=s["embers"]-110,gold=s["gold"],owned=s["owned"],available=True)
                sent+=1
                if sent==1:self.shot("03-earned-ember-rival-raid")
                s=self.toggle_raids(s)
            for slot in [14,16,18,20][max(0,s["owned"]-4):]:
                if s["owned"]>=8 or s["gold"]<100:break
                # The actual geometry advertises only valid slots.
                try:self.wait(target_pattern("SLOT",w,s["gold"],s["owned"],slot),timeout=2)
                except AssertionError:break
                s=self.recruit(s,slot,"vanguard")
            self.ready(s)
            self.state(wave=w+1,phase="wave")
        m=self.wait(r"SS_NATIVE_VANGUARD_RESULT (\{[^\n]+\})",timeout=300)
        result=json.loads(m.group(1));assert result["team_size"]==self.size and result["winner"] in (-1,0,1)
        assert result["arena"]=="vanguard" and result.get("arena_variant","classic")==self.variant and result["team_sent"][0]>=sent>0 and all(score[0]==6 for score in result["team_scores"]),result
        verify_meters(self.logs(),self.size)
        if self.mode=="ranked":
            assert result["team_sent"][0]!=result["team_sent"][1], "Ranked run must include genuine asymmetric opponent dispatch"
            side=self.state(phase="finished")["team"]
            receipt=json.loads(self.wait(r"SS_NATIVE_VANGUARD_RANK_RECEIPT (\{[^\n]+\})").group(1))
            rate=0 if result["winner"]==-1 else (16 if result["winner"]==side else -16)
            assert receipt["recorded"] and receipt["delta"]==rate and receipt["profile"]["rating"]==1000+rate
            (self.out/"rating-receipt.json").write_text(json.dumps(receipt,indent=2))
        if self.verify_debrief:self.match_debrief_proof(result,receipt if self.mode=="ranked" else None)
        if self.verify_art:verify_visuals(self.logs(),self.mode)
        if self.variant=="obsidian-foundry" and self.mode=="offline":self.wait(r"SS_NATIVE_ROAD_SPEED 130\b")
        assert all(hits>0 for hits in result["fighter_hits"])
        self.shot("04-real-six-wave-result")
        if self.peer:
            assert self.peer.wait(timeout=90)==0
            rows=re.findall(r"VANGUARD_CI_REAL_RESULT (\d+) (\d+) (\d+) (-?\d+) (\[[^\n]+\])",(self.out/"independent-peers.log").read_text())
            assert len(rows)==2*self.size-1
            assert len({(side,seat) for _,side,seat,_,_ in rows})==len(rows)
            for n,side,seat,winner,scores in rows:
                assert int(n)==self.size and int(winner)==result["winner"] and json.loads(scores)==result["team_scores"]
            if self.signal_proof:
                own,issuer,gate=self.signal_proof
                observed=re.findall(r"VANGUARD_CI_PEER_SIGNAL (\d+) (\d+) (\d+) help (\d+)",(self.out/"independent-peers.log").read_text())
                assert len(observed)==self.size-1
                assert all(int(side)==own and int(source)==issuer and int(target)==gate for side,seat,source,target in observed)
                assert len({seat for _,seat,_,_ in observed})==self.size-1
                (self.out/"team-signal-proof.json").write_text(json.dumps({"team":own,"issuer":issuer,"gate":gate,"receiving_teammates":len(observed),"receiving_rivals":0},indent=2))
        else:
            record=json.loads(self.adb("shell","run-as",self.package,"cat","files/custom-games-records-v1.json"))
            key="vanguard:"+str(self.size)+(":"+self.variant if self.variant!="classic" else "")+(":veteran" if self.difficulty=="veteran" else "")
            assert record["records"][key]["plays"]==1
            if self.difficulty=="veteran":
                standard_key=key.removesuffix(":veteran")
                assert record["records"].get(standard_key,{}).get("plays",0)==0
                assert re.search(r"SS_NATIVE_VANGUARD_VETERAN_ACTION [1-7] recruit",self.logs())
                assert re.search(r"SS_NATIVE_VANGUARD_VETERAN_ACTION [1-7] worker",self.logs())
                assert re.search(r"SS_NATIVE_VANGUARD_VETERAN_ACTION [1-7] send",self.logs())
                assert result["team_sent"][1]>0
                (self.out/"veteran-record.json").write_text(json.dumps(record["records"][key],indent=2))
        if self.mode=="ranked":
            peers=re.findall(r"VANGUARD_CI_RANK_RECEIPT (\d+) (\d+) (\{[^\n]+\})",(self.out/"independent-peers.log").read_text())
            assert len(peers)==2*self.size-1
            for peer_side,seat,raw in peers:
                peer_receipt=json.loads(raw)
                delta=0 if result["winner"]==-1 else (16 if int(peer_side)==result["winner"] else -16)
                assert peer_receipt["recorded"] and peer_receipt["delta"]==delta and peer_receipt["profile"]["rating"]==1000+delta
            after=len(self.logs())
            self.adb("shell","input","keyevent","KEYCODE_BACK")
            self.wait(fr"SS_NATIVE_VANGUARD_RANKED_SELECTION true {self.size} false",after=after)
            self.control("VANGUARD_LADDER",after)
            self.wait(r"SS_NATIVE_VANGUARD_LADDER_END \d+ \d+",after=after)
            ladder=parse_ladder_diagnostic(self.logs()[after:]);assert ladder is not None
            assert ladder["size"]==self.size and ladder["profile"]["rating"]==receipt["profile"]["rating"] and len(ladder["rows"])==2*self.size
            assert sum(row["rating"] for row in ladder["rows"])==1000*2*self.size
            standing=ladder["standing"]
            own=next(row for row in ladder["rows"] if row["name"]==ladder["profile"]["name"])
            assert standing["position"]==own["position"] and standing["population"]==2*self.size and standing["played"]==1
            assert standing["remaining"]==1150-receipt["profile"]["rating"]
            assert standing["streak"]==(1 if receipt["delta"]>0 else (-1 if receipt["delta"]<0 else 0))
            self.shot("06-real-ranked-ladder")
            (self.out/"ladder.json").write_text(json.dumps(ladder,indent=2))
        self.video.wait(timeout=80);self.adb("pull",path,str(self.out/"05-real-combat.mp4"))
        assert (self.out/"05-real-combat.mp4").stat().st_size>10000
        (self.out/"result.json").write_text(json.dumps(result,indent=2))
        (self.out/"verification.txt").write_text(f"PASS actual installed Android 14 emulator Vanguard Clash {self.size}v{self.size} {self.mode} {self.variant}, paid fighters, earned Ember send, worker income, six actual waves and authoritative native result. No public hosting or physical phone claim.\n")

def run(package,out,mode,size,expected_art,verify_art=False,variant="classic",new_layout=False,verify_tactics=False,verify_team_ping=False,verify_guide=False,verify_debrief=False,difficulty="standard",verify_forecast=False,verify_squad_cards=False,verify_warrior_stats=False,verify_full_map_builder=False):Fixture(package,out,mode,size,expected_art,verify_art,variant,new_layout,verify_tactics,verify_team_ping,verify_guide,verify_debrief,difficulty,verify_forecast,verify_squad_cards,verify_warrior_stats,verify_full_map_builder).run()
