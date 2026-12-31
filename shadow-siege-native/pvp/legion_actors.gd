class_name SiegeLegionActors
extends SiegeVanguardActors
## Existing original warrior art for original roles; original distinct
## campaign guardian illustrations and attack poses for new role bodies.
const RUNELORD_ATLAS=preload("res://assets/legion-runelord-atlas.webp")
const STORMSHOT_ATLAS=preload("res://assets/legion-stormshot-atlas.webp")
const IRONCLAD_ATLAS=preload("res://assets/legion-ironclad-atlas.webp")
const FROSTBOW_ATLAS=preload("res://assets/legion-frostbow-atlas.webp")
const LEGION_ATLASES={"runelord":RUNELORD_ATLAS,"stormshot":STORMSHOT_ATLAS,"ironclad":IRONCLAD_ATLAS,"frostbow":FROSTBOW_ATLAS}
func legion_role_frame(role:String,mode:String,pose:int)->Texture2D:
	var index:=0
	if pose in range(4):
		if mode=="walk":index=1+pose
		elif mode=="attack":index=5+pose
	var key:="%s:%d"%[role,index]
	if not fighter_frames.has(key):
		var region:=AtlasTexture.new();region.atlas=LEGION_ATLASES[role];region.region=Rect2(Vector2(index%3,floori(float(index)/3.0))*512,Vector2.ONE*512);region.filter_clip=true;fighter_frames[key]=region
	return fighter_frames[key]
func fighter_texture(f:Dictionary)->Texture2D:
	var role:=str(f.kind)
	if LEGION_ATLASES.has(role):return legion_role_frame(role,str(f.mode),int(f.pose))
	if SiegeVanguardBoard.LEGION_SPECS.has(role):
		var spec:Dictionary=SiegeVanguardBoard.LEGION_SPECS[role]
		var pose:=int(f.pose) if f.mode=="attack" else -1
		return guardian_texture({"kind":str(spec.art),"pose":pose})
	return super(f)
func fighter_metrics(f:Dictionary)->Dictionary:
	var result:=super(f)
	if f.kind=="ironclad":
		var body:=float(result.body)*1.12;result.body=body
		result.center=Vector2(result.ground)-Vector2(0,body*(450.0/512.0-.5))
		var width:=tile*.85;result.bar=Rect2(Vector2(result.center)+Vector2(-width*.5,-body*.46-tile*.035),Vector2(width,maxf(3.0,tile*.08)))
	if SiegeVanguardBoard.LEGION_SPECS.has(str(f.kind)) and not LEGION_ATLASES.has(str(f.kind)) and f.mode=="walk":
		var bob:=sin(float(f.progress)*TAU*1.7)*tile*.045
		result.center+=Vector2(0,bob)
	return result

## Both animations derive from real host King combat effects.
func effect(fx:Dictionary)->void:
	if fx.kind not in ["legion_king_strike","legion_king_hit"]:super(fx);return
	var origin:=at(fx.origin);var target:=at(fx.target)
	if not visible(origin,tile*3.0) and not visible(target,tile*3.0):return
	var alpha:=clampf(float(fx.time)/maxf(.001,float(fx.duration)),0.0,1.0)
	if fx.kind=="legion_king_strike":
		var heading:=origin.direction_to(target).angle();var radius:=maxf(tile*.8,origin.distance_to(target)+tile*.27)
		draw_arc(origin,radius,heading-.8,heading+.8,28,Color("#ffd783",alpha*.85),maxf(3.0,tile*.15),true)
		draw_arc(origin,radius*.91,heading-.65,heading+.65,24,Color("#fff5d6",alpha),maxf(1.4,tile*.06),true)
		draw_circle(target,tile*.34,Color("#ffe8ac",alpha*.38))
		for i in range(7):
			var direction:=Vector2.from_angle(heading-.9+i*.3)
			draw_line(target+direction*tile*.16,target+direction*tile*(.4+(1-alpha)*.7),Color("#fff1c7",alpha),maxf(1.0,tile*.045),true)
	else:
		draw_circle(target,tile*(.75+(1.0-alpha)*.45),Color("#ff4c30",alpha*.24))
		draw_arc(target,tile*(.85+(1.0-alpha)*.65),0,TAU,32,Color("#ff9473",alpha),maxf(2.0,tile*.10),true)
