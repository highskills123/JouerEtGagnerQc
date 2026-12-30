class_name SiegeRuneDraftActors
extends SiegeSharedActors
## Original guardian families use actual pose/state where available.
## All eight original guardian families have genuine model-driven cast art.
## Idle portraits remain distinct from real battlefield states.
const DRAFT_IDLE:Dictionary={"nova":"draft-nova-painted","gale":"draft-gale-painted","bell":"draft-bell-painted","sun":"draft-sun-painted","moon":"draft-moon-painted","warder":"draft-warder-painted","weaver":"draft-weaver-painted","dial":"draft-dial-painted"}
var diagnostic_prefix:String="DRAFT"
const CAST_FAMILIES:Array[String]=["nova","gale","bell","moon","sun","warder","weaver","dial"]
## Load a single legal paid guardian family during preparation, so the
## first attack does not decode textures on the active wave's draw path.
func prewarm_cast_family(kind:String)->void:
	if kind not in CAST_FAMILIES:return
	for pose in range(4):guardian_texture({"kind":kind,"pose":pose})
const ADDITIONAL_POSES:Dictionary={"etcher":"etcher-hd","quill":"runic-quill-hd","exorcist":"seal-monk-hd"}
func guardian_texture(t:Dictionary)->Texture2D:
	var kind:=str(t.kind)
	if kind in CAST_FAMILIES and int(t.pose)>=0:return texture("draft-%s-cast-%d"%[kind,clampi(int(t.pose),0,3)])
	if DRAFT_IDLE.has(kind):return texture(DRAFT_IDLE[kind])
	if ADDITIONAL_POSES.has(kind):return texture("%s-%d"%[ADDITIONAL_POSES[kind],clampi(int(t.pose),0,3)])
	return super(t)
func prewarm_spire_guard()->void:
	for pose in range(4):texture("starbound-sentinel-walk-%d"%pose)
static func spire_guard_pose(e:Dictionary)->int:
	return posmod(floori(float(e.get("progress",0))*8.0),4)
func enemy_texture(e:Dictionary)->Texture2D:
	var kind:=str(e.kind)
	if kind==SiegeRuneFusionBattle.SPIRE_GUARD:return texture("starbound-sentinel-walk-%d"%spire_guard_pose(e))
	if kind=="archivist":return texture("archivist-hd-%d"%clampi(int(e.get("action_pose",0)),0,3))
	if kind=="tempest":
		var pose:=int(e.get("action_pose",-1))
		return texture("tempest-king-action-%d"%pose) if pose>=0 else texture("tempest-king-painted")
	return super(e)

func draw_tower(t:Dictionary)->void:
	super(t)
	if OS.is_debug_build() and OS.has_feature("android") and not reported.has("draft-tower:"+str(t.kind)):
		reported["draft-tower:"+str(t.kind)]=true
		print("SS_NATIVE_"+diagnostic_prefix+"_TOWER_DRAW ",t.kind)
	if OS.is_debug_build() and OS.has_feature("android") and t.kind in CAST_FAMILIES:
		var key:="draft-cast:%s:%d"%[t.kind,int(t.pose)]
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_"+diagnostic_prefix+"_CAST_DRAW ",t.kind," ",int(t.pose))
func draw_enemy(e:Dictionary)->void:
	super(e)
	if OS.is_debug_build() and OS.has_feature("android") and e.kind==SiegeRuneFusionBattle.SPIRE_GUARD:
		var pose:=spire_guard_pose(e)
		var key:="spire-guard-pose:%d"%pose
		if not reported.has(key):
			reported[key]=true
			print("SS_NATIVE_SPIRE_GUARD_WALK_DRAW ",pose," ",int(e.id))
	if OS.is_debug_build() and OS.has_feature("android") and e.kind in ["tempest","archivist","sovereign"] and not reported.has("draft-boss:"+str(e.kind)):
		reported["draft-boss:"+str(e.kind)]=true
		print("SS_NATIVE_"+diagnostic_prefix+"_BOSS_DRAW ",e.kind," ",int(e.id))

func effect(fx:Dictionary)->void:
	if fx.kind=="spire_guard_recharge":
		var center:=at(fx.target)
		if not visible(center,tile*1.5):return
		var life:=clampf(float(fx.time)/float(fx.duration),0,1)
		var radius:=tile*(.28+.56*(1-life))
		var ink:=Color("#c5b5ff")
		draw_arc(center,radius,0,TAU,36,Color(ink,life),maxf(2.0,tile*.065),true)
		draw_arc(center,radius*.67,0,TAU,28,Color(.78,.93,1.0,life*.78),maxf(1.4,tile*.04),true)
		for i in range(6):
			var d:=Vector2.from_angle(float(i)*TAU/6.0+(1-life)*.8)
			draw_line(center+d*radius*.74,center+d*radius*1.18,Color(ink,life*.84),maxf(1.3,tile*.05),true)
		if OS.is_debug_build() and OS.has_feature("android") and not reported.has("spire-guard-recharge"):
			reported["spire-guard-recharge"]=true;print("SS_NATIVE_SPIRE_GUARD_RECHARGE_DRAW")
		return
	if fx.kind not in ["draft_nova_impact","draft_gale_impact","draft_bell_impact","draft_moon_impact","draft_sun_impact","draft_warder_impact","draft_weaver_impact","draft_dial_impact","moon"]:super(fx);return
	var origin:=at(fx.origin);var target:=at(fx.target)
	if not visible(origin,tile*2) and not visible(target,tile*2):return
	var alpha:=clampf(float(fx.time)/float(fx.duration),0,1);var ink:=Color.from_string(str(fx.color),Color.WHITE)
	if fx.kind=="draft_nova_impact":
		var radius:=float(fx.radius)*tile
		var art:=texture("storm-sigil-vfx")
		draw_set_transform(target,(1-alpha)*.7)
		draw_texture_rect(art,Rect2(-Vector2.ONE*radius,Vector2.ONE*radius*2),false,Color(1,1,1,alpha*.85))
		draw_set_transform(Vector2.ZERO)
		draw_arc(target,radius*(.65+.35*(1-alpha)),0,TAU,40,Color(ink,alpha),maxf(1.4,tile*.05),true)
		for i in range(8):
			var d:=Vector2.from_angle(TAU*float(i)/8.0)
			draw_line(target+d*radius*.45,target+d*radius*(.72+.28*(1-alpha)),Color(ink,alpha*.8),maxf(1.0,tile*.025),true)
	elif fx.kind=="draft_gale_impact":
		var art:=texture("sora-gale-vfx");var d:=target-origin
		draw_set_transform(target,d.angle())
		draw_texture_rect(art,Rect2(-Vector2.ONE*tile*.66,Vector2.ONE*tile*1.32),false,Color(1,1,1,alpha))
		draw_set_transform(Vector2.ZERO)
		draw_line(origin,target,Color(ink,alpha*.40),maxf(1.3,tile*.06),true)
	elif fx.kind=="draft_bell_impact":
		# Echo rings expand from the fixed actual impact point, never
		# follow an escaped target.
		var radius:=tile*float(fx.radius)
		for offset in [0.0,.25,.50]:
			var t:=clampf(1.0-alpha+offset,0,1)
			draw_arc(target,radius*(.25+.75*t),0,TAU,44,Color(ink,alpha*(1-offset)),maxf(1.3,tile*.05),true)
		draw_circle(target,radius*.12,Color(1,1,1,alpha))
	elif fx.kind=="draft_sun_impact":
		# Actual contact is the model's beam endpoint, not an invented hit.
		draw_line(origin,target,Color(ink,alpha*.45),maxf(1.5,tile*.10),true)
		draw_line(origin,target,Color(1.0,.96,.74,alpha*.80),maxf(1.0,tile*.035),true)
		var radius:=tile*(.28+.48*(1-alpha))
		draw_arc(target,radius,0,TAU,36,Color(ink,alpha),maxf(1.2,tile*.035),true)
		for n in range(8):
			var d:=Vector2.from_angle(TAU*float(n)/8.0)
			draw_line(target+d*radius*.65,target+d*radius*1.25,Color(ink,alpha*.82),maxf(1.0,tile*.025),true)
	elif fx.kind=="draft_warder_impact":
		var radius:=tile*(.22+.45*(1-alpha))
		draw_line(origin,target,Color(ink,alpha*.52),maxf(1.2,tile*.04),true)
		draw_arc(target,radius,0,TAU,36,Color(ink,alpha),maxf(1.4,tile*.035),true)
		for n in range(6):
			var d:=Vector2.from_angle(TAU*float(n)/6.0+(1-alpha)*.25)
			var leaf:=d.orthogonal()*radius*.20
			draw_colored_polygon(PackedVector2Array([target+d*radius*.60,target+d*radius+leaf,target+d*radius*1.24,target+d*radius-leaf]),Color(ink,alpha*.85))
	elif fx.kind=="draft_weaver_impact":
		var radius:=tile*(.24+.36*(1-alpha))
		draw_line(origin,target,Color(ink,alpha*.60),maxf(1.3,tile*.055),true)
		for n in range(5):
			var a:=target+Vector2.from_angle(TAU*float(n)/5.0)*radius
			var b:=target+Vector2.from_angle(TAU*float((n+2)%5)/5.0)*radius
			draw_line(a,b,Color(ink,alpha*.85),maxf(1.1,tile*.025),true)
			draw_circle(a,maxf(1.3,tile*.055),Color(1,.91,1,alpha))
	elif fx.kind=="draft_dial_impact":
		var radius:=tile*(.30+.35*(1-alpha))
		draw_line(origin,target,Color(ink,alpha*.44),maxf(1.2,tile*.04),true)
		draw_arc(target,radius,0,TAU,36,Color(ink,alpha*.92),maxf(1.4,tile*.04),true)
		for n in range(12):
			var d:=Vector2.from_angle(float(n)*TAU/12.0)
			draw_line(target+d*radius*.78,target+d*radius,Color(ink,alpha),maxf(1.0,tile*.022),true)
		var hand:=Vector2.from_angle(-PI*.5+TAU*(1-alpha))
		draw_line(target,target+hand*radius*.76,Color(1,.92,.66,alpha),maxf(1.2,tile*.04),true)
	else:
		var d:=target-origin
		var width:=tile*(1.55 if fx.kind=="moon" else .8)
		var art:=texture("moon-etch-sigil")
		draw_set_transform(target,d.angle() if fx.kind!="moon" else (1-alpha)*1.3)
		draw_texture_rect(art,Rect2(-Vector2.ONE*width*.5,Vector2.ONE*width),false,Color(1,1,1,alpha))
		draw_set_transform(Vector2.ZERO)
		draw_line(origin,target,Color(ink,alpha*.55),maxf(1.4,tile*.04),true)
	if OS.is_debug_build() and OS.has_feature("android") and not reported.has(str(fx.kind)):
		reported[str(fx.kind)]=true;print("SS_NATIVE_"+diagnostic_prefix+"_ACTUAL_IMPACT_DRAW ",fx.kind)
