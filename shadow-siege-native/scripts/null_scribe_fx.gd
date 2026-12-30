class_name SiegeNullScribeFX
extends RefCounted
## The spell removes real marks instantly. This visual is its impact and
## recovery only; no anticipation claims a cleanse before one happens.
const VISUAL_TIME:float=1.2
static func visual(e:Dictionary)->Dictionary:
	if e.get("type")!="nullscribe" or float(e.get("hp",0))<=0:return {"pose":0,"remaining":0.0,"count":0}
	var remaining:=clampf(float(e.get("null_visual",0.0)),0.0,VISUAL_TIME)
	var count:=maxi(0,int(e.get("null_cleanse_count",0)))
	if remaining<=0.0 or count<=0:return {"pose":0,"remaining":0.0,"count":0}
	return {"pose":1 if remaining>.8 else (2 if remaining>.4 else 3),"remaining":remaining/VISUAL_TIME,"count":count}
static func draw(canvas:CanvasItem,pos:Vector2,unit:float,e:Dictionary,cinematic:bool)->void:
	var v:=visual(e)
	if v.pose==0:return
	var remaining:=float(v.remaining)
	var progress:=1.0-remaining
	var radius:=unit*(.64+progress*.43)
	var tint:=Color(0.72,0.78,0.97,remaining*.88)
	# Actual successful cleanse produces a crossed expanding silver seal;
	# it fades and fragments while the original simulation continues.
	for i in range(4):
		var angle:=float(i)*PI*.5+progress*.25
		canvas.draw_arc(pos,radius,angle,angle+.92,12,tint,maxf(2.0,unit*.052),true)
	if v.pose==1:
		for angle in [PI*.25,PI*.75]:
			var arm:=Vector2.from_angle(angle)*radius*.6
			canvas.draw_line(pos-arm,pos+arm,Color(.9,.93,1.0,remaining),maxf(2.0,unit*.04),true)
	if cinematic:
		canvas.draw_arc(pos,radius*1.12,progress*PI,progress*PI+TAU*.55,26,Color(.66,.61,1.0,.29*remaining),1.5,true)
	# One small mark for each actually cleansed ally, capped visually only.
	var count:=mini(6,int(v.count))
	for i in range(count):
		var angle:=-PI*.5+TAU*float(i)/float(count)+progress*.4
		var at:=pos+Vector2.from_angle(angle)*radius*1.06
		canvas.draw_circle(at,maxf(1.5,unit*.035),tint,true,-1.0,true)
