class_name SiegeElementalCovenantActors
extends SiegeCrownbreakerActors
func _init()->void:diagnostic_prefix="COVENANT"
func draw_enemy(e:Dictionary)->void:
	super(e)
	if OS.is_debug_build() and OS.has_feature("android"):
		var lane:=int(e.lane);var key:="covenant-lane:%d"%lane
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_COVENANT_LANE_DRAW ",lane)
func effect(fx:Dictionary)->void:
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
