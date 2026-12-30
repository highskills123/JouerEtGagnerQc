class_name SiegeQuillFX
extends RefCounted
## A real instantaneous quill strike already happened; the visual marks
## its contact and recovery, never delays the damage or invents a mark.
static func draw(canvas:CanvasItem,origin:Vector2,target:Vector2,unit:float,alpha:float,marked:bool,cinematic:bool)->void:
	var fade:=clampf(alpha,0.0,1.0)
	var direction:=(target-origin).normalized()
	var at:=origin+direction*unit*.30
	var side:=direction.orthogonal()
	var strength:=minf(1.0,fade*2.0)
	canvas.draw_line(at,target,Color(.60,.52,.90,.25*fade),maxf(3.0,unit*.12),true)
	canvas.draw_line(at,target,Color(.84,.78,1.0,strength*.88),maxf(2.0,unit*.04),true)
	if cinematic:
		var stroke:=PackedVector2Array([at,at.lerp(target,.35)+side*unit*.08,at.lerp(target,.70)-side*unit*.06,target])
		canvas.draw_polyline(stroke,Color(1.0,.96,1.0,strength*.65),1.5,true)
	if not marked:
		canvas.draw_circle(target,maxf(2.0,unit*.07),Color(.93,.88,1.0,fade*.7),true,-1.0,true)
		return
	var radius:=unit*(.16+.17*(1.0-fade))
	var hue:=Color(.83,.75,1.0,fade*.9)
	canvas.draw_arc(target,radius,0,TAU,24,hue,2.5,true)
	# A small quill-shaped crossed inscription, only on an actually marked foe.
	for i in range(4):
		var angle:=PI*.25+PI*.5*float(i)
		var axis:=Vector2.from_angle(angle)
		canvas.draw_line(target+axis*radius*.66,target+axis*radius*1.1,hue,1.7,true)
	if cinematic:
		canvas.draw_arc(target,radius*1.30,PI*.2,PI*1.6,22,Color(.64,.59,.96,fade*.35),1.5,true)
