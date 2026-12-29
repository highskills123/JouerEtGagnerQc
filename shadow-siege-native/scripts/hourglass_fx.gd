class_name SiegeHourglassFX
extends RefCounted
## Shared native/ranked visual-only cue tied to the real time cycle.
static func pose_for_phase(phase:String)->int:
	match phase:
		"charge":return 1
		"surge":return 2
		"slowed":return 3
		_:return 0
static func draw(canvas:CanvasItem,at:Vector2,extent:float,direction:Vector2,phase:String,remaining:float)->void:
	if phase=="charge":
		var radius:=extent*.65
		canvas.draw_arc(at,radius,0,TAU,28,Color(.37,.24,.13,.72),3,true)
		canvas.draw_arc(at,radius,-PI*.5,-PI*.5+TAU*clampf(remaining/.8,0.0,1.0),28,Color("#f6d398"),3,true)
		for i in range(4):
			var v:=Vector2.from_angle(PI*.5*float(i))
			canvas.draw_line(at+v*radius*.84,at+v*radius,Color("#f6d398"),2,true)
	elif phase=="surge":
		var dir:=direction.normalized() if direction.length_squared()>.001 else Vector2.RIGHT
		var normal:=dir.orthogonal()
		var alpha:=clampf(remaining/1.1,0.0,1.0)
		for i in range(3):
			var origin:=at+normal*(float(i)-1.0)*extent*.15
			canvas.draw_line(origin-dir*extent*.22,origin-dir*extent*(.65+alpha*.35),Color(.50,.94,.96,.45+alpha*.35),maxf(1.5,extent*.035),true)
		canvas.draw_arc(at,extent*.57,0,TAU,24,Color("#8ffbf0"),2,true)
	elif phase=="slowed":
		var radius:=extent*.62
		for i in range(4):
			var angle:=float(i)*PI*.5
			canvas.draw_arc(at,radius,angle,angle+.50,8,Color(.65,.86,1.0,.72),2.4,true)
