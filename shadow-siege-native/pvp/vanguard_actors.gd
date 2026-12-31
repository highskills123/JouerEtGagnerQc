class_name SiegeVanguardActors
extends SiegeSharedActors
## Four original distinct warrior atlases, driven by real authoritative
## movement/attack/HP frames, never substituted campaign heroes.
const BULWARK_ATLAS=preload("res://assets/vanguard-bulwark-atlas.webp")
const RANGER_ATLAS=preload("res://assets/vanguard-ranger-atlas.webp")
const ARCANIST_ATLAS=preload("res://assets/vanguard-arcanist-atlas.webp")
const VANGUARD_ATLAS=preload("res://assets/vanguard-vanguard-atlas.webp")
const ROLE_ATLASES={"bulwark":BULWARK_ATLAS,"ranger":RANGER_ATLAS,"arcanist":ARCANIST_ATLAS,"vanguard":VANGUARD_ATLAS}
var fighter_frames:Dictionary={}
func role_frame(role:String,mode:String,pose:int)->Texture2D:
	var index:=0
	if pose in range(4):
		if mode=="walk":index=1+pose
		elif mode=="attack":index=5+pose
	var key:="%s:%d"%[role,index]
	if not fighter_frames.has(key):
		var frame:=AtlasTexture.new();frame.atlas=ROLE_ATLASES[role];frame.region=Rect2(Vector2(index%3,floori(float(index)/3.0))*512,Vector2(512,512));frame.filter_clip=true
		fighter_frames[key]=frame
	return fighter_frames[key]
func fighter_texture(f:Dictionary)->Texture2D:
	var role:=str(f.kind);var mode:=str(f.mode);var pose:=int(f.pose)
	if ROLE_ATLASES.has(role):return role_frame(role,mode,pose)
	return null
func draw_fighter(f:Dictionary)->void:
	var p:=at(f.at)
	if not visible(p,tile*1.6):return
	var ink:=SiegeSharedTerrain.COLORS[int(f.owner)];var alive:=float(f.hp)>0
	var alpha:=1.0 if alive else .30
	draw_circle(p+Vector2(0,tile*.23),tile*.35,Color("#121621"))
	draw_arc(p+Vector2(0,tile*.23),tile*.35,0,TAU,28,Color(ink,alpha),maxf(1.2,tile*.04),true)
	var offset:=Vector2.ZERO
	actor(fighter_texture(f),p+offset,tile*(1.40 if f.kind=="bulwark" else 1.27),int(f.face),Color(1,1,1,alpha))
	var bar:=Rect2(p-Vector2(tile*.35,tile*.66),Vector2(tile*.70,maxf(3.0,tile*.08)))
	draw_rect(bar,Color("#1b1720"))
	var ratio:=clampf(float(f.hp)/maxf(1,float(f.max_hp)),0,1)
	draw_rect(Rect2(bar.position,Vector2(bar.size.x*ratio,bar.size.y)),Color("#91e4b7") if ratio>.25 else Color("#f4817d"))
	SiegeGuardianTierFX.draw_seal(self,p,tile,int(f.level))
	var badge:=p+Vector2(-tile*.31,-tile*.31);var radius:=maxf(5.0,tile*.13)
	draw_circle(badge,radius,Color("#171622"));draw_arc(badge,radius,0,TAU,20,ink,maxf(1.2,tile*.027),true)
	label_at(badge+Vector2(0,radius*.35),str(int(f.owner)+1),ink,maxi(9,roundi(radius*1.4)))
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="vanguard:%s:%s:%d"%[f.kind,f.mode,int(f.pose)]
		if not reported.has(key):
			reported[key]=true;print("SS_NATIVE_VANGUARD_FIGHTER_DRAW ",int(f.id)," ",int(f.owner)," ",f.kind," ",f.mode," ",int(f.pose))
			var art:=fighter_texture(f) as AtlasTexture
			if art!=null:print("SS_NATIVE_VANGUARD_ATLAS_DRAW ",f.kind," ",f.mode," ",int(f.pose)," ",art.atlas.resource_path," ",int(art.region.position.x)," ",int(art.region.position.y)," ",int(art.region.size.x)," ",int(art.region.size.y))
func _draw()->void:
	super()
	if tile<=0 or state.is_empty():return
	for f in state.get("fighters",[]):draw_fighter(f)

func effect(fx:Dictionary)->void:
	if fx.kind not in ["vanguard_strike","vanguard_bash"]:super(fx);return
	var origin:=at(fx.origin);var target:=at(fx.target)
	if not visible(origin,tile*1.5) and not visible(target,tile*1.5):return
	var alpha:=clampf(float(fx.time)/maxf(.001,float(fx.duration)),0,1)
	var heading:=origin.direction_to(target).angle();var radius:=maxf(tile*.45,origin.distance_to(target)+tile*.18)
	var ink:=Color("#ffe1b0") if fx.kind=="vanguard_strike" else Color("#a3e9de")
	draw_arc(origin,radius,heading-.72,heading+.72,20,Color(ink,alpha*.78),maxf(2.1,tile*.09),true)
	draw_arc(origin,radius*.90,heading-.56,heading+.56,18,Color("#fff5dd",alpha*.95),maxf(1.0,tile*.032),true)
	draw_circle(target,tile*.16,Color(ink,alpha*.7),true,-1,true)
	for i in range(5):
		var angle:=heading-.7+float(i)*.35;var d:=Vector2.from_angle(angle)
		draw_line(target+d*tile*.12,target+d*tile*(.21+(1.0-alpha)*.28),Color(ink,alpha),maxf(1.0,tile*.035),true)
