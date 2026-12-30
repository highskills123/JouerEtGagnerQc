"""Real Android native co-op controls; no fake simulation or injected score."""
from pathlib import Path
import atexit, json, re, subprocess, time
class Coop:
    def __init__(self, package, output):
        self.package=package;self.out=Path(output);self.out.mkdir(exist_ok=True)
        assert self.adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or self.adb("shell","getprop","ro.boot.qemu").strip()==b"1"
        atexit.register(self.diag)
    def adb(self,*args):return subprocess.check_output(["adb",*args])
    def logs(self):return self.adb("logcat","-d","-v","brief").decode(errors="replace")
    def wait(self,pattern,timeout=180):
        deadline=time.monotonic()+timeout
        while time.monotonic()<deadline:
            matches=list(re.finditer(pattern,self.logs()))
            if matches:return matches[-1]
            time.sleep(.22)
        raise AssertionError("Missing actual co-op Android evidence "+pattern)
    def tap(self,name):
        m=self.wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
        self.adb("shell","input","tap",*m.groups());time.sleep(.20)
    def shot(self,name):(self.out/(name+".png")).write_bytes(self.adb("exec-out","screencap","-p"))
    def diag(self):
        try:(self.out/"final-logcat.txt").write_text(self.logs());self.shot("99-final-screen")
        except Exception as err:print(err)
    def open(self):
        self.adb("shell","am","force-stop",self.package)
        assert b"Success" in self.adb("shell","pm","clear",self.package)
        self.adb("logcat","-c")
        assert b"Status: ok" in self.adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",self.package+"/com.godot.game.GodotAppLauncher")
        for control in ["MODES","CUSTOM_GAMES","CUSTOM_HERO_DEFENSE","HERO_COOP"]:self.tap(control)
    def own(self,text=None):
        matches=list(re.finditer(r"SS_NATIVE_COOP_OWN (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)",text if text is not None else self.logs()))
        return tuple(map(int,matches[-1].groups())) if matches else (0,0,0,0,-1,-1)
    def equip(self):
        for kind,slot,base in [("EDGE",1,85),("FOCUS",2,95)]:
            before=self.own()
            if before[slot]>=3 or before[0]<base*(before[slot]+1):continue
            self.tap("COOP_GEAR_"+kind)
            deadline=time.monotonic()+10
            while time.monotonic()<deadline:
                now=self.own()
                if now[slot]>before[slot] and now[0]<before[0]:break
                time.sleep(.2)
            else:raise AssertionError("Actual co-op equipment purchase was not confirmed")
    def fight(self,mode):
        self.wait(r"SS_NATIVE_COOP_PHASE build 0 4 yuki")
        self.equip();assert self.own()[:3]==(40,1,1)
        self.shot("01-actual-four-hero-preparation")
        move_last=None;cast_last=None;aim=False;initial=self.own();cast_count=0;seen_move=False;seen_spell=False
        for wave in range(1,6):
            self.tap("COOP_WAVE");self.wait(fr"SS_NATIVE_COOP_PHASE wave {wave} 4 yuki")
            deadline=time.monotonic()+240
            while time.monotonic()<deadline:
                log=self.logs()
                if "SS_NATIVE_COOP_RESULT "+mode+" " in log or re.search(fr"SS_NATIVE_COOP_PHASE build {wave} 4 yuki",log):break
                current=self.own(log)
                phase=list(re.finditer(fr"SS_NATIVE_COOP_PHASE wave {wave} 4 yuki",log))
                current_log=log[phase[-1].end():] if phase else ""
                if current[3]>cast_count:
                    cast_count=current[3];aim=False
                    if not seen_spell:self.shot("03-actual-coop-human-spell");seen_spell=True
                if not seen_move and current[4:]!=initial[4:]:
                    self.shot("02-actual-coop-human-move");seen_move=True
                moves=list(re.finditer(r"SS_NATIVE_TOUCH COOP_MOVE_TARGET (\d+) (\d+)",current_log))
                casts=list(re.finditer(r"SS_NATIVE_TOUCH COOP_CAST_TARGET (\d+) (\d+)",current_log))
                cm=(casts[-1].start(),casts[-1].groups()) if casts else None
                mm=(moves[-1].start(),moves[-1].groups()) if moves else None
                if cm and cm!=cast_last:
                    if not aim:self.tap("COOP_SPELL");aim=True
                    self.adb("shell","input","tap",*cm[1]);cast_last=cm;time.sleep(.13)
                elif mm and mm!=move_last and not aim:
                    self.adb("shell","input","tap",*mm[1]);move_last=mm;time.sleep(.13)
                else:time.sleep(.15)
            else:raise AssertionError("Actual co-op wave did not end")
            if wave<5:self.equip()
            aim=False;move_last=None;cast_last=None
        m=self.wait(r"SS_NATIVE_COOP_RESULT "+mode+r" (\{[^\n]+?\})(?: true| false|\n)")
        result=json.loads(m.group(1));assert result["won"] and result["size"]==4 and result["waves"]==5 and result["kills"]>0
        assert seen_move and seen_spell
        self.wait(r"SS_NATIVE_COOP_HERO_DRAW \d+ yuki attack ")
        self.wait(r"SS_NATIVE_COOP_HERO_DRAW \d+ akira (attack|relocation) ")
        self.wait(r"SS_NATIVE_CUSTOM_HERO_SPELL_DRAW yuki ")
        self.shot("04-actual-coop-final-result")
        return result
