class_name SiegeRuneLeechFX
extends RefCounted
## Read-only presentation of the existing selected, nonstacking drain.
## A seal that already blocks skill recovery is not falsely attributed to a Leech.
static func link_state(battle:SiegeBattle)->Dictionary:
	var recovery:=battle.hero_skill_recovery()
	var empty:Dictionary={"active":false,"source_id":-1,"recovering":false,"recovery":recovery}
	if battle.hero_seal_time>0:return empty
	var source:=battle.hero_leech_source()
	if source.is_empty():return empty
	return {"active":true,"source_id":int(source.id),"source_point":battle.point(source),"recovering":battle.skill_cd>0.0,"recovery":recovery}
static func pose_for(e:Dictionary,view:Dictionary,elapsed:float)->int:
	if e.get("type")!="leech" or float(e.get("hp",0.0))<=0.0:return 0
	if float(e.get("freeze",0.0))>0.0 or float(e.get("silence",0.0))>0.0:return 3
	if bool(view.get("active",false)) and int(view.get("source_id",-1))==int(e.get("id",-2)):
		return 1+posmod(floori(elapsed/.42),2) if bool(view.get("recovering",false)) else 1
	return 0
static func tether_points(from:Vector2,to:Vector2,phase:float,amplitude:float)->PackedVector2Array:
	var points:=PackedVector2Array()
	var perpendicular:=(to-from).normalized().orthogonal()
	for i in range(13):
		var t:=float(i)/12.0
		var wave:=sin(PI*t)*sin(TAU*t*1.7-phase)*amplitude
		points.append(from.lerp(to,t)+perpendicular*wave)
	points[0]=from;points[-1]=to
	return points
static func draw(canvas:CanvasItem,hero:Vector2,source:Vector2,unit:float,elapsed:float,recovering:bool,cinematic:bool)->void:
	var strength:=1.0 if recovering else .45
	var points:=tether_points(hero,source,elapsed*3.6,unit*.10 if cinematic and recovering else 0.0)
	canvas.draw_polyline(points,Color(.43,.31,.72,.46*strength),maxf(3.0,unit*.082),true)
	canvas.draw_polyline(points,Color(.75,.66,.98,.90*strength),maxf(2.0,unit*.038),true)
	canvas.draw_arc(hero,unit*.62,0,TAU,28,Color(.72,.64,.96,.82*strength),3,true)
	if cinematic and recovering:
		var second:=tether_points(hero,source,elapsed*3.6+PI,unit*.075)
		canvas.draw_polyline(second,Color(.85,.78,1.0,.38),1.6,true)
		for i in range(3):
			# Real drain motes travel from the afflicted hero toward its
			# actual source, following the simulation clock (not wall time).
			var t:=fposmod(elapsed*.8+float(i)/3.0,1.0)
			var j:=mini(11,floori(t*12.0))
			var at:=points[j].lerp(points[j+1],t*12.0-float(j))
			canvas.draw_circle(at,maxf(1.5,unit*.042),Color("#f1e6ff"),true,-1.0,true)
