class_name SiegeCrownbreakerActors
extends SiegeRuneDraftActors
## All existing original native bosses retain their own real action art.
## The original Prism Oracle has distinct release and recovery poses driven
## by its actual completed or interrupted threefold seal.
func _init()->void:diagnostic_prefix="CROWN"
func prewarm_boss(kind:String)->void:
	var families:Dictionary={"tempest":"tempest-king-action","sovereign":"jade-sovereign-ritual","archivist":"archivist-hd","empress":"mirror-manifest","chronarch":"chronarch-ritual","prismoracle":"crown-prism-oracle-hd"}
	if families.has(kind):
		for pose in range(4):texture("%s-%d"%[families[kind],pose])
	var idle:Dictionary={"tempest":"tempest-king-painted","sovereign":"jade-sovereign-painted","empress":"mirror-empress-painted","chronarch":"chronarch-painted"}
	if idle.has(kind):texture(idle[kind])
	if kind=="sovereign":texture("jade-ritual-ring-painted");texture("jade-ritual-break-painted")
func enemy_texture(e:Dictionary)->Texture2D:
	var kind:=str(e.kind);var pose:=int(e.get("action_pose",-1))
	match kind:
		"empress":return texture("mirror-manifest-%d"%pose) if pose>=0 else texture("mirror-empress-painted")
		"chronarch":return texture("chronarch-ritual-%d"%pose) if pose>=0 else texture("chronarch-painted")
		"prismoracle":return texture("crown-prism-oracle-hd-%d"%clampi(pose,0,3))
		"reflection":return texture("crown-reflection-painted")
		"husk":return texture("mirror-husk-walk-%d"%posmod(floori(float(e.progress)*8.0),4))
		"splinter":return texture("mirror-splinter-painted")
		"cog":return texture("cog-revenant-walk-%d"%posmod(floori(float(e.progress)*8.0),4))
		"opal":return texture("opal-float-%d"%posmod(floori(float(e.progress)*8.0),4))
		"nullscribe":return texture("null-scribe-hd-0")
	return super(e)
func boss_vfx_phase(e:Dictionary)->String:
	if not e.get("crown_boss",false):return ""
	match e.kind:
		"tempest":return SiegeTempestFX.phase(float(e.charge_left),float(e.dash_left),float(e.ground_left))
		"archivist":return str(SiegeArchivistFX.visual(e.study_state).phase)
		"chronarch":return SiegeChronarchFX.phase(float(e.charge_left),float(e.chrono_break_left),float(e.chrono_lock_left))
		"sovereign":return "charge" if float(e.charge_left)>0 else ""
	return ""
func draw_enemy(e:Dictionary)->void:
	if e.get("crown_boss",false) and e.kind=="sovereign" and float(e.charge_left)>0:
		var progress:=1.0-clampf(float(e.charge_left)/2.6,0,1);var width:=tile*(2.15+.7*progress)
		draw_set_transform(at(e.at),progress*TAU*.45)
		draw_texture_rect(texture("jade-ritual-ring-painted"),Rect2(-Vector2.ONE*width*.5,Vector2.ONE*width),false,Color(1,1,1,.45+.35*progress))
		draw_set_transform(Vector2.ZERO)
	super(e)
	if not e.get("crown_boss",false):return
	var p:=at(e.at);var left:=float(e.get("charge_left",0.0));var duration:=float(e.get("charge_max",1.0));var ink:=Color("#ffd69b")
	var phase:=boss_vfx_phase(e)
	if e.kind=="tempest":
		var heading:=Vector2(float(e.dash_heading[0]),float(e.dash_heading[1]))
		SiegeTempestFX.draw(self,p,tile*1.30,heading,left,float(e.dash_left),float(e.ground_left))
	elif e.kind=="archivist":SiegeArchivistFX.draw_ritual(self,p,tile*1.32,e.study_state,true)
	elif e.kind=="chronarch":SiegeChronarchFX.draw(self,p,Vector2.ONE*tile,tile*1.42,left,int(e.charge_contacts),float(e.chrono_break_left),float(e.chrono_lock_left))
	elif left>0 and duration>0:
		var progress:=clampf(left/duration,0,1);var r:=tile*.95
		draw_arc(p,r,0,TAU,40,Color("#554765"),maxf(1.2,tile*.045),true)
		draw_arc(p,r,-PI*.5,-PI*.5+TAU*progress,40,ink,maxf(1.8,tile*.06),true)
		if e.kind=="prismoracle":
			var sigil:=texture("threefold-seal-sigil")
			var width:=tile*2.0
			draw_set_transform(p,(1-progress)*.6);draw_texture_rect(sigil,Rect2(-Vector2.ONE*width*.5,Vector2.ONE*width),false,Color(1,1,1,.45));draw_set_transform(Vector2.ZERO)
		var required:=clampi(int(e.get("charge_required",0)),0,4)
		for i in range(required):
			var at:=p+Vector2((float(i)-float(required-1)*.5)*tile*.20,-tile*1.15)
			draw_circle(at,maxf(2.0,tile*.065),Color("#eaf8bd") if i<int(e.get("charge_contacts",0)) else Color("#8774a7"))
	if int(e.get("ward_guards",0))>0:
		var ward:=int(e.ward_guards)
		for i in range(ward):
			var at:=p+Vector2((float(i)-float(ward-1)*.5)*tile*.26,-tile*.95)
			var r:=tile*.09;draw_colored_polygon(PackedVector2Array([at+Vector2(0,-r),at+Vector2(r,0),at+Vector2(0,r),at+Vector2(-r,0)]),Color("#e0aaff"))
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="crown-boss:%s:%d"%[e.kind,int(e.get("action_pose",-1))]
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_"+diagnostic_prefix+"_BOSS_POSE_DRAW ",e.kind," ",int(e.get("action_pose",-1)))
		if not phase.is_empty() and phase!="idle":
			var fx_key:="crown-fx:%s:%s"%[e.kind,phase]
			if not reported.has(fx_key):reported[fx_key]=true;print("SS_NATIVE_"+diagnostic_prefix+"_BOSS_FX ",e.kind," ",phase)
func effect(fx:Dictionary)->void:
	if fx.kind not in ["jade_ritual_break","jade_ritual_heal","mirror_ward_break"]:super(fx);return
	var p:=at(fx.target)
	if not visible(p,tile*3):return
	var alpha:=clampf(float(fx.time)/float(fx.duration),0,1)
	var art:Texture2D=load("res://assets/mirror-ward-shatter.svg") if fx.kind=="mirror_ward_break" else texture("jade-ritual-break-painted" if fx.kind=="jade_ritual_break" else "jade-ritual-ring-painted")
	var width:=tile*(1.65+1.7*(1.0-alpha))
	draw_set_transform(p,(1.0-alpha)*.45)
	draw_texture_rect(art,Rect2(-Vector2.ONE*width*.5,Vector2.ONE*width),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="crown-fx:"+str(fx.kind)
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_"+diagnostic_prefix+"_BOSS_EFFECT ",fx.kind)
