class_name SiegeTempestFX
extends RefCounted
## Shared native visual-only storm cue selected by actual authoritative
## charge/dash/grounding timers. Never computes a hit or moves any actor.
static func phase(charge:float,dash:float,ground:float)->String:
	if ground>0.0:return "grounded"
	if dash>0.0:return "dash"
	if charge>0.0:return "charge"
	return ""
static func route_direction(route:Array,progress:float,tile:Vector2)->Vector2:
	if route.size()<2:return Vector2.RIGHT
	var i:=clampi(floori(progress),0,route.size()-2)
	var step:Vector2=(Vector2(route[i+1])-Vector2(route[i]))*tile
	return step.normalized() if step.length_squared()>.001 else Vector2.RIGHT
static func draw(canvas:CanvasItem,at:Vector2,extent:float,heading:Vector2,charge:float,dash:float,ground:float)->void:
	var kind:=phase(charge,dash,ground)
	if kind=="":return
	var tint:=Color("#91e6ff")
	if kind=="charge":
		var power:=1.0-clampf(charge/1.2,0.0,1.0)
		var radius:=extent*(.62+power*.14)
		canvas.draw_circle(at,radius,Color(.20,.72,1.0,.08+power*.10))
		canvas.draw_arc(at,radius,-PI*.5,-PI*.5+TAU*clampf(charge/1.2,0.0,1.0),40,Color("#ffdfa0"),maxf(2.0,extent*.05),true)
		for i in range(6):
			var angle:=TAU*float(i)/6.0+power
			var dir:=Vector2.from_angle(angle)
			var side:=dir.orthogonal()
			var start:=at+dir*radius
			var mid:=start+side*extent*.09-dir*extent*.17
			var stop:=at+dir*radius*.45
			canvas.draw_polyline(PackedVector2Array([start,mid,stop]),tint,maxf(1.5,extent*.035),true)
	elif kind=="dash":
		# Trail follows the real connected route edge, including vertical bends.
		var dir:=heading.normalized() if heading.length_squared()>.001 else Vector2.RIGHT
		var normal:=dir.orthogonal()
		var opacity:=clampf(dash/1.8,0.0,1.0)
		for i in range(3):
			var offset:=normal*(float(i)-1.0)*extent*.15
			var start:=at+offset-dir*extent*.10
			var elbow:=start-dir*extent*.46+normal*(1.0 if i%2==0 else -1.0)*extent*.12
			var stop:=start-dir*extent*(1.0+float(i)*.12)
			canvas.draw_polyline(PackedVector2Array([start,elbow,stop]),Color(.35,.83,1.0,opacity*.80),maxf(1.5,extent*.05),true)
	else:
		var age:=1.0-clampf(ground/.55,0.0,1.0)
		var radius:=extent*(.45+age*.60)
		for i in range(8):
			var dir:=Vector2.from_angle(float(i)*TAU/8.0)
			var point:=at+dir*radius
			canvas.draw_line(point-dir*extent*.13,point,Color(.86,.98,1.0,1.0-age),maxf(1.6,extent*.045),true)
		canvas.draw_arc(at,radius,0,TAU,36,Color(.88,.98,1.0,(1.0-age)*.70),2,true)
