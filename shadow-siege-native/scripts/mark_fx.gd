class_name SiegeMarkFX
extends RefCounted
## Compact persistent status glyphs from real mark timers. No combat
## logic, no invented marks, and no duplicate tactical rings.
const DARK=Color("#20182c")
static func active_marks(e:Dictionary)->Array[Dictionary]:
	var marks:Array[Dictionary]=[]
	if float(e.get("hp",0.0))<=0.0:return marks
	for row in [["quill",2.8,Color("#b4e3ff")],["etcher",3.5,Color("#e6c3ff")],["harp",3.0,Color("#edadd9")]]:
		var remaining:=float(e.get(str(row[0])+"_time",0.0))
		if remaining>0.0:marks.append({"kind":row[0],"fraction":clampf(remaining/float(row[1]),0.0,1.0),"color":row[2]})
	return marks
static func draw_badges(canvas:CanvasItem,pos:Vector2,unit:float,e:Dictionary)->void:
	var marks:=active_marks(e)
	if marks.is_empty():return
	var radius:=maxf(5.0,unit*.105)
	var spacing:=radius*2.36
	for i in range(marks.size()):
		var mark:Dictionary=marks[i]
		var at:=pos+Vector2((float(i)-(float(marks.size())-1.0)*.5)*spacing,unit*.63)
		var ink:Color=mark.color
		canvas.draw_circle(at,radius*1.07,Color(DARK,.90),true,-1.0,true)
		canvas.draw_arc(at,radius,0,TAU,20,Color(.30,.23,.38,.95),1.8,true)
		canvas.draw_arc(at,radius,-PI*.5,-PI*.5+TAU*float(mark.fraction),20,ink,2.0,true)
		match str(mark.kind):
			"quill":
				# Feather: next normal hero hit.
				var tip:=at+Vector2(radius*.44,-radius*.44)
				var base:=at+Vector2(-radius*.42,radius*.42)
				canvas.draw_line(base,tip,ink,1.5,true)
				canvas.draw_line(at+Vector2(-radius*.30,-radius*.12),at+Vector2(radius*.12,-radius*.12),ink,1.3,true)
				canvas.draw_line(at+Vector2(radius*.10,radius*.28),at+Vector2(radius*.12,-radius*.12),ink,1.3,true)
			"etcher":
				# Crescent: next hero skill.
				canvas.draw_circle(at,radius*.55,ink,true,-1.0,true)
				canvas.draw_circle(at+Vector2(radius*.23,-radius*.17),radius*.44,DARK,true,-1.0,true)
			"harp":
				# Three strings: next hit by a different guardian.
				var a:=at+Vector2(-radius*.40,-radius*.43)
				var b:=at+Vector2(radius*.43,radius*.40)
				var c:=at+Vector2(-radius*.40,radius*.40)
				canvas.draw_polyline(PackedVector2Array([a,b,c,a]),ink,1.4,true)
				for j in range(2):
					var x:=radius*(-.14+.25*j)
					canvas.draw_line(at+Vector2(x,radius*.39),at+Vector2(x,radius*(-.17+.26*j)),ink,1.1,true)
