class_name SiegeElementalCovenantActors
extends SiegeCrownbreakerActors
func _init()->void:diagnostic_prefix="COVENANT"
func guardian_texture(t:Dictionary)->Texture2D:
	if t.kind=="cinderfrost":return texture("cinderfrost-oracle-hd-%d"%clampi(int(t.pose),0,3))
	return super(t)
func prewarm_cast_family(kind:String)->void:
	if kind=="cinderfrost":
		for i in range(4):guardian_texture({"kind":kind,"pose":i})
	else:super(kind)
func draw_tower(t:Dictionary)->void:
	super(t)
	if t.kind=="cinderfrost" and OS.is_debug_build() and OS.has_feature("android"):
		var key:="cinderfrost:%d"%int(t.pose)
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_CINDERFROST_DRAW ",int(t.pose))
func enemy_texture(e:Dictionary)->Texture2D:
	if e.kind=="concordance":
		var pose:=posmod(floori(float(e.progress)*8.0),2)+(0 if e.get("concordance_ward",false) else 2)
		return texture("concordance-golem-hd-%d"%pose)
	return super(e)
func draw_enemy(e:Dictionary)->void:
	super(e)
	if e.kind=="concordance" and e.get("concordance_ward",false):
		var p:=at(e.at);var inks:Array[Color]=[Color("#ffaf76"),Color("#99e9ff"),Color("#e6c2ff"),Color("#a7f2bb")]
		for i in range(4):draw_arc(p,tile*.64,float(i)*PI*.5,float(i+1)*PI*.5-.14,12,Color(inks[i],.72),maxf(1.3,tile*.05),true)
	if OS.is_debug_build() and OS.has_feature("android") and e.kind=="concordance":
		var ward:bool=e.get("concordance_ward",false);var pose:=posmod(floori(float(e.progress)*8.0),2)+(0 if ward else 2)
		var walk_key:="concordance-walk:%d"%pose
		if not reported.has(walk_key):reported[walk_key]=true;print("SS_NATIVE_CONCORDANCE_WALK ",pose," ",ward)
	if OS.is_debug_build() and OS.has_feature("android"):
		var lane:=int(e.lane);var key:="covenant-lane:%d"%lane
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_COVENANT_LANE_DRAW ",lane)
func effect(fx:Dictionary)->void:
	if fx.kind=="concordance_ward_break":
		var p:=at(fx.target)
		if visible(p,tile*2):
			var alpha:=clampf(float(fx.time)/float(fx.duration),0,1);var r:=tile*(.45+(1-alpha)*.85)
			var inks:Array[Color]=[Color("#ffaf76"),Color("#99e9ff"),Color("#e6c2ff"),Color("#a7f2bb")]
			for i in range(8):
				var d:=Vector2.from_angle(TAU*float(i)/8);var tip:=p+d*r
				draw_colored_polygon(PackedVector2Array([tip+d*tile*.17,tip+d.orthogonal()*tile*.085,tip-d*tile*.10]),Color(inks[i%4],alpha))
			if OS.is_debug_build() and OS.has_feature("android") and not reported.has("concordance-break"):reported["concordance-break"]=true;print("SS_NATIVE_CONCORDANCE_WARD_BREAK_DRAW")
		return
	if fx.kind in ["draft_cinderfrost_impact","cinderfrost_dual"]:
		draw_cinderfrost_impact(fx);return
	if fx.kind!="covenant_link":super(fx);return
	var p:=at(fx.target);var origin:=at(fx.origin)
	if not visible(p,tile*2) and not visible(origin,tile):return
	var alpha:=clampf(float(fx.time)/float(fx.duration),0,1)
	var from_color:=Color(str(SiegeElementalCovenantBattle.SCHOOL_INK[fx.school_from]))
	var to_color:=Color(str(SiegeElementalCovenantBattle.SCHOOL_INK[fx.school_to]))
	var r:=tile*float(fx.radius)*(.7+(1-alpha)*.45)
	draw_circle(p,r,Color(to_color,alpha*.14),true,-1.0,true)
	draw_line(origin,p,Color(to_color,alpha*.45),maxf(1.4,tile*.05),true)
	for i in range(6):
		var angle:=TAU*float(i)/6.0+(1-alpha)*.7
		draw_arc(p,r,angle,angle+.8,10,Color(from_color if i%2==0 else to_color,alpha),maxf(1.5,tile*.07),true)
		var spark:=p+Vector2.from_angle(angle)*r;draw_circle(spark,maxf(1.6,tile*.055),Color(to_color if i%2==0 else from_color,alpha))
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="covenant-link:%s:%s"%[fx.school_from,fx.school_to]
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_COVENANT_REAL_LINK_DRAW ",fx.school_from," ",fx.school_to)

func draw_cinderfrost_impact(fx:Dictionary)->void:
	var p:=at(fx.target);var origin:=at(fx.origin)
	if not visible(p,tile*2) and not visible(origin,tile):return
	var alpha:=clampf(float(fx.time)/float(fx.duration),0,1);var dual:bool=fx.kind=="cinderfrost_dual"
	var hot:=Color("#ffb372");var ice:=Color("#98e9ff")
	var r:=tile*(.33+(1-alpha)*(.60 if dual else .32))
	var dir:=(p-origin).normalized();var side:=dir.orthogonal()
	for i in [-1,1]:
		var ink:=hot if i==1 else ice
		var elbow:=origin.lerp(p,.6)+side*float(i)*tile*.13
		draw_polyline(PackedVector2Array([origin,elbow,p]),Color(ink,alpha*.86),maxf(1.5,tile*.065),true)
		draw_arc(p,r,0 if i==1 else PI,PI if i==1 else TAU,24,Color(ink,alpha),maxf(1.5,tile*.065),true)
	if dual:
		for i in range(8):
			var d:=Vector2.from_angle(TAU*float(i)/8)
			draw_line(p+d*r*.5,p+d*r,Color(hot if i%2==0 else ice,alpha),maxf(1.3,tile*.032),true)
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="cinderfrost-impact:"+str(fx.kind)
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_CINDERFROST_IMPACT ",fx.kind)
