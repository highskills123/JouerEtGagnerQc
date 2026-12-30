class_name SiegeAbyssalActors
extends SiegeRuneDraftActors
## Original local Abyssal boss artwork follows the real seal model and
## one-shot gate-call effect. Nothing is inferred from elapsed video.
func _init()->void:diagnostic_prefix="ABYSSAL"
func prewarm_oracle()->void:
	for pose in range(4):texture("abyssal-oracle-hd-%d"%pose)
func enemy_texture(e:Dictionary)->Texture2D:
	if e.get("abyssal_oracle",false):return texture("abyssal-oracle-hd-%d"%clampi(int(e.get("action_pose",0)),0,3))
	return super(e)
func draw_enemy(e:Dictionary)->void:
	super(e)
	if OS.is_debug_build() and OS.has_feature("android"):
		var lane_key:="abyssal-lane:%d"%int(e.lane)
		if not reported.has(lane_key):reported[lane_key]=true;print("SS_NATIVE_ABYSSAL_LANE_DRAW ",int(e.lane))
	if not e.get("abyssal_oracle",false):return
	var center:=at(e.at);var left:=float(e.seal_left)
	if left>0:
		var radius:=tile*.93;var progress:=clampf(left/2.8,0,1)
		draw_arc(center,radius,0,TAU,48,Color("#515784"),maxf(1.2,tile*.05),true)
		draw_arc(center,radius,-PI*.5,-PI*.5+TAU*progress,48,Color("#b6ebff"),maxf(2.0,tile*.06),true)
		var required:=clampi(int(e.seal_required),1,4);var actual:=int(e.seal_sources)
		for i in range(required):
			var p:=center+Vector2((float(i)-float(required-1)*.5)*tile*.20,-tile*1.0)
			var r:=tile*.075
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0)]),Color("#e1fff5") if i<actual else Color("#8367b3"))
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="abyssal-oracle:%d"%int(e.action_pose)
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_ABYSSAL_ORACLE_DRAW ",int(e.action_pose)," ",int(e.id))
func effect(fx:Dictionary)->void:
	if fx.kind!="abyssal_gate_call":super(fx);return
	var origin:=at(fx.origin);var gate:=at(fx.target)
	if not visible(origin,tile*2) and not visible(gate,tile*2):return
	var alpha:=clampf(float(fx.time)/float(fx.duration),0,1)
	var ink:=Color("#a4d8ff")
	# A thin readable actual connection from the caster to the opposite
	# gate, not a full-screen opaque flash. Rings show the real destination.
	draw_line(origin,gate,Color(ink,alpha*.35),maxf(1.4,tile*.09),true)
	draw_line(origin,gate,Color("#dfe9ff",alpha*.7),maxf(1.0,tile*.028),true)
	var radius:=tile*(.43+.7*(1-alpha))
	draw_arc(gate,radius,0,TAU,40,Color(ink,alpha),maxf(1.6,tile*.05),true)
	draw_arc(gate,radius*.72,0,TAU,36,Color("#d0a7ff",alpha*.8),maxf(1.2,tile*.035),true)
	for n in range(6):
		var p:=gate+Vector2.from_angle(float(n)*TAU/6.0)*radius
		draw_circle(p,maxf(1.5,tile*.04),Color("#e6e8ff",alpha))
	if OS.is_debug_build() and OS.has_feature("android") and not reported.has("abyssal-call"):
		reported["abyssal-call"]=true;print("SS_NATIVE_ABYSSAL_GATE_CALL_DRAW ",fx.target)
