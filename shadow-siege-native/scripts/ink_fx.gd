class_name SiegeInkFX
extends RefCounted
## Real hero-hit veil counters select presentation only. The existing
## 40% guardian resistance ends at the real second normal hero strike.
const BREAK_TIME:float=.9
static func visual(e:Dictionary)->Dictionary:
	if e.get("type")!="ink":return {"pose":0,"remaining_hits":0,"rupture":0.0}
	var hits:=clampi(int(e.get("ink_hits",0)),0,2)
	var rupture:=clampf(float(e.get("ink_break_visual",0.0))/BREAK_TIME,0.0,1.0)
	if hits<2:return {"pose":hits,"remaining_hits":2-hits,"rupture":0.0}
	return {"pose":2 if rupture>0.0 else 3,"remaining_hits":0,"rupture":rupture}
static func draw(canvas:CanvasItem,pos:Vector2,unit:float,e:Dictionary,cinematic:bool)->void:
	if float(e.get("hp",0.0))<=0.0:return
	var v:=visual(e)
	var remaining:int=v.remaining_hits
	var radius:=unit*.66
	if remaining>0:
		canvas.draw_arc(pos,radius,0,TAU,28,Color(.16,.10,.27,.72),4,true)
		canvas.draw_arc(pos,radius,-PI/2,-PI/2+TAU*float(remaining)/2.0,30,Color("#d6bfff"),4,true)
		# Each actual hero hit extinguishes a protective ink shard.
		for i in range(2):
			var at:=pos+Vector2((float(i)-.5)*unit*.28,-unit*.80)
			var r:=unit*.085
			var poly:=PackedVector2Array([at+Vector2(0,-r),at+Vector2(r,0),at+Vector2(0,r),at+Vector2(-r,0)])
			canvas.draw_colored_polygon(poly,Color("#e8d6ff") if i<remaining else Color("#352941"))
			poly.append(poly[0]);canvas.draw_polyline(poly,Color("#ac93cf"),1.5,true)
	elif v.pose==2:
		var t:=float(v.rupture)
		var spread:=radius*(1.02+(1.0-t)*.55)
		for i in range(6):
			var angle:=float(i)*TAU/6.0+(1.0-t)*.25
			canvas.draw_arc(pos,spread,angle,angle+.36,9,Color(.85,.72,1.0,t*.85),maxf(2.0,unit*.054),true)
		if cinematic:
			canvas.draw_arc(pos,spread*1.13,0,TAU,32,Color(.77,.54,1.0,t*.27),2.0,true)
