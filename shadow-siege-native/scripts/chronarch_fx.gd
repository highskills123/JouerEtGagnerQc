class_name SiegeChronarchFX
extends RefCounted
## Shared visual-only clockwork tell. Radius matches the actual lock radius.
static func phase(charge:float,broken:float,locked:float)->String:
	if broken>0.0:return "interrupted"
	if locked>0.0:return "locked"
	if charge>0.0:return "charge"
	return ""
static func draw(canvas:CanvasItem,at:Vector2,tile:Vector2,extent:float,charge:float,sources:int,broken:float,locked:float)->void:
	var kind:=phase(charge,broken,locked)
	if kind=="":return
	var radius:=extent*.72
	var gold:=Color("#ffd191")
	var cyan:=Color("#8ffbf0")
	if kind=="charge":
		var ring:=PackedVector2Array()
		for i in range(49):
			ring.append(at+Vector2.from_angle(TAU*float(i)/48.0)*tile*2.4)
		canvas.draw_polyline(ring,Color(.98,.69,.32,.44),maxf(1.3,extent*.025),true)
		canvas.draw_arc(at,radius,0,TAU,40,Color(.60,.37,.16,.80),maxf(2.0,extent*.04),true)
		canvas.draw_arc(at,radius,-PI*.5,-PI*.5+TAU*clampf(charge/2.8,0.0,1.0),40,gold,maxf(2.0,extent*.06),true)
		for i in range(12):
			var v:=Vector2.from_angle(float(i)*TAU/12.0)
			canvas.draw_line(at+v*radius*.88,at+v*radius,gold,maxf(1.0,extent*.022),true)
		for i in range(3):
			var v:=Vector2.from_angle(-PI*.5+float(i-1)*.7)
			var p:=at+v*radius*1.16
			var ink:=cyan if i<clampi(sources,0,3) else gold
			canvas.draw_circle(p,extent*.085,Color("#172535"))
			canvas.draw_arc(p,extent*.085,0,TAU,18,ink,2.0,true)
			if i<sources:canvas.draw_circle(p,extent*.052,cyan)
	else:
		var remaining:=broken/.65 if kind=="interrupted" else locked/.75
		var alpha:=clampf(remaining,0.0,1.0)
		var ink:=cyan if kind=="interrupted" else gold
		ink.a=alpha
		var wave:=radius*(1.0+(1.0-alpha)*.9)
		canvas.draw_arc(at,wave,0,TAU,36,ink,maxf(1.5,extent*.042),true)
		for i in range(8):
			var dir:=Vector2.from_angle(TAU*float(i)/8.0+(1.0-alpha)*.35)
			var p:=at+dir*wave
			canvas.draw_line(p-dir*extent*.12,p+dir.orthogonal()*extent*.09,ink,maxf(1.4,extent*.035),true)
