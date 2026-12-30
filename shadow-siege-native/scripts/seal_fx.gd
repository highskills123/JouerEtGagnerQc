class_name SiegeSealFX
extends RefCounted
## Shows the actual authoritative support silence, never a boss or
## an ordinary hit that did not produce a silence status.
static func is_silenced(e:Dictionary)->bool:
	return e.get("type") in SiegeBattle.SILENCE_SUPPORT_TYPES and float(e.get("hp",0.0))>0 and float(e.get("silence",0.0))>0.0
static func draw_silence(canvas:CanvasItem,pos:Vector2,unit:float,e:Dictionary)->void:
	if not is_silenced(e):return
	var time_left:=clampf(float(e.silence)/2.5,0.0,1.0)
	var at:=pos+Vector2(0,-unit*.78)
	var radius:=unit*.15
	var color:=Color("#c0f2e5")
	canvas.draw_circle(at,radius*1.05,Color(.07,.16,.18,.84),true,-1.0,true)
	canvas.draw_arc(at,radius,0,TAU,20,Color(.24,.43,.43,.9),2.0,true)
	canvas.draw_arc(at,radius,-PI*.5,-PI*.5+TAU*time_left,20,color,2.0,true)
	var slash:=Vector2(.65,-.65)*radius
	canvas.draw_line(at-slash,at+slash,color,2.1,true)
static func draw_cast(canvas:CanvasItem,origin:Vector2,target:Vector2,unit:float,alpha:float,silenced:bool,cinematic:bool)->void:
	var fade:=clampf(alpha,0.0,1.0)
	var at:=origin+(target-origin).normalized()*unit*.30
	canvas.draw_line(at,target,Color(.29,.72,.65,.32*fade),maxf(3.0,unit*.11),true)
	canvas.draw_line(at,target,Color(.79,.96,.91,.95*fade),maxf(2.0,unit*.038),true)
	if not silenced:
		canvas.draw_circle(target,unit*.06,Color(.78,.95,.9,fade*.75),true,-1.0,true)
		return
	var radius:=unit*(.18+.32*(1.0-fade))
	var tint:=Color(.74,.96,.86,fade*.87)
	canvas.draw_arc(target,radius,0,TAU,28,tint,3,true)
	var slash:=Vector2(.70,-.70)*radius
	canvas.draw_line(target-slash,target+slash,tint,maxf(2.0,unit*.04),true)
	if cinematic:
		canvas.draw_arc(target,radius*1.25,-PI*.2,PI*1.4,26,Color(.50,.92,.79,fade*.36),1.6,true)
