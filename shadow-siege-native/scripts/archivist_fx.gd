class_name SiegeArchivistFX
extends RefCounted
## Pure presentation of the actual Archivist study ritual.
## No timers, hits, HP, hero-CD or gameplay are changed here.
const CHARGE_TIME:float=3.2
const RECOVER_TIME:float=1.2
static func visual(e:Dictionary)->Dictionary:
	if e.get("type")!="archivist" or float(e.get("hp",0))<=0:return {"pose":0,"phase":"idle"}
	var hits:=clampi(int(e.get("study_hits",0)),0,2)
	var charge:=clampf(float(e.get("study_charge",0.0)),0.0,CHARGE_TIME)
	if charge>0:
		return {"pose":1 if charge>CHARGE_TIME*.5 else 2,"phase":"charge","remaining":charge/CHARGE_TIME,"hits":hits}
	var recover:=clampf(float(e.get("study_recover",0.0)),0.0,RECOVER_TIME)
	if recover>0 and int(e.get("boss_phase",0))>0:
		return {"pose":3,"phase":"broken" if hits>=2 else "sealed","remaining":recover/RECOVER_TIME,"hits":hits}
	return {"pose":0,"phase":"idle"}
static func draw_ritual(canvas:CanvasItem,pos:Vector2,unit:float,e:Dictionary,cinematic:bool)->void:
	var v:=visual(e)
	if v.phase=="idle":return
	var fraction:=float(v.remaining)
	var radius:=unit*.73
	if v.phase=="charge":
		# Two visible gems are the actual normal-hero-hit counter. The arc is
		# time remaining, not a guessed danger radius or damage preview.
		canvas.draw_arc(pos,radius,0,TAU,36,Color(.12,.08,.22,.9),maxf(3.0,unit*.075),true)
		canvas.draw_arc(pos,radius,-PI*.5,-PI*.5+TAU*fraction,36,Color("#cfd4ff"),maxf(2.8,unit*.057),true)
		if cinematic:
			canvas.draw_arc(pos,radius*1.08,0,TAU,28,Color(.65,.42,1.0,.30),2.0,true)
		for i in range(2):
			var at:=pos+Vector2((float(i)-.5)*unit*.27,-unit*.82)
			var size:=unit*.095
			var poly:=PackedVector2Array([at+Vector2(0,-size),at+Vector2(size,0),at+Vector2(0,size),at+Vector2(-size,0)])
			canvas.draw_colored_polygon(poly,Color("#f3f0ff") if i<int(v.hits) else Color("#39294e"))
			poly.append(poly[0]);canvas.draw_polyline(poly,Color("#aeb6ff"),1.8,true)
	else:
		var broken:bool=v.phase=="broken"
		var ink:=Color("#f3edff") if broken else Color("#a69eff")
		var spread:=radius*(1.03+(1.0-fraction)*.28)
		for i in range(6):
			var angle:=TAU*float(i)/6.0
			var part:=.30 if broken else .72
			canvas.draw_arc(pos,spread,angle,angle+part,8,Color(ink,fraction*.88),maxf(2.0,unit*.05),true)
