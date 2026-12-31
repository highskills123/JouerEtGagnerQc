class_name SiegeVanguardActors
extends SiegeSharedActors
## Four original distinct warrior atlases, driven by real authoritative
## movement/attack/HP frames, never substituted campaign heroes.
const BULWARK_ATLAS=preload("res://assets/vanguard-bulwark-atlas.webp")
const RANGER_ATLAS=preload("res://assets/vanguard-ranger-atlas.webp")
const ARCANIST_ATLAS=preload("res://assets/vanguard-arcanist-atlas.webp")
const VANGUARD_ATLAS=preload("res://assets/vanguard-vanguard-atlas.webp")
const DAWNKEEPER_ATLAS=preload("res://assets/vanguard-dawnkeeper-atlas.webp")
const ROLE_ATLASES={"dawnkeeper":DAWNKEEPER_ATLAS,"bulwark":BULWARK_ATLAS,"ranger":RANGER_ATLAS,"arcanist":ARCANIST_ATLAS,"vanguard":VANGUARD_ATLAS}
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
func fighter_metrics(f:Dictionary)->Dictionary:
	var p:=at(f.at);var portrait:bool=SiegeVanguardBoard.portrait_variant(str(state.get("arena_variant","classic")))
	var scale:float=(1.82 if f.kind=="bulwark" else 1.65) if portrait else (1.50 if f.kind=="bulwark" else 1.38)
	var body:=tile*scale;var ground:=p+Vector2(0,tile*.18)
	# All four original atlas frames use the same 450/512 foot baseline.
	var center:=ground-Vector2(0,body*(450.0/512.0-.5))
	var width:=tile*(.85 if portrait else .74)
	var bar:=Rect2(center+Vector2(-width*.5,-body*.46-tile*.035),Vector2(width,maxf(3.0,tile*.08)))
	return {"ground":ground,"center":center,"body":body,"bar":bar}
func draw_fighter(f:Dictionary)->void:
	var p:=at(f.at)
	if not visible(p,tile*2.0):return
	var metrics:=fighter_metrics(f)
	var ink:=SiegeSharedTerrain.COLORS[int(f.owner)];var alive:=float(f.hp)>0
	var alpha:=1.0 if alive else .30
	draw_circle(metrics.ground,tile*.35,Color("#121621"))
	draw_arc(metrics.ground,tile*.35,0,TAU,28,Color(ink,alpha),maxf(1.2,tile*.04),true)
	actor(fighter_texture(f),metrics.center,float(metrics.body),int(f.face),Color(1,1,1,alpha))
	var bar:Rect2=metrics.bar
	draw_rect(bar,Color("#1b1720"))
	var ratio:=clampf(float(f.hp)/maxf(1,float(f.max_hp)),0,1)
	draw_rect(Rect2(bar.position,Vector2(bar.size.x*ratio,bar.size.y)),Color("#91e4b7") if ratio>.25 else Color("#f4817d"))
	SiegeGuardianTierFX.draw_seal(self,p,tile,int(f.level))
	var radius:=maxf(5.0,tile*.13);var badge:=bar.position-Vector2(radius+2,-bar.size.y*.5)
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
	var ordered:Array=state.get("fighters",[]).duplicate()
	ordered.sort_custom(func(a,b):return float(a.at[1])<float(b.at[1]) if float(a.at[1])!=float(b.at[1]) else int(a.id)<int(b.id))
	for f in ordered:draw_fighter(f)
	for id in summon_bursts:
		if visible(at(summon_bursts[id].cell),tile):draw_summon_burst(int(id))
	for id in upgrade_bursts:
		if visible(at(upgrade_bursts[id].cell),tile):draw_upgrade_burst(int(id))

## Only real paid formation mutations between accepted nearby snapshots
## create the original rune ring and tier crest. No initial/reconnect replay.
func capture_paid_tier_changes(value:Dictionary)->void:
	if state.is_empty() or value.get("protocol")!=state.get("protocol") or value.get("team")!=state.get("team") or value.get("seat")!=state.get("seat") or value.get("arena_variant","classic")!=state.get("arena_variant","classic") or int(value.tick)<int(state.tick) or int(value.tick)-int(state.tick)>15:
		upgrade_bursts.clear();summon_bursts.clear();reported_upgrade_phases.clear();reported_summon_phases.clear();return
	var old:Dictionary={};var current:Dictionary={};var now:=int(value.tick)
	for row in state.get("fighters",[]):old[int(row.id)]=row
	for row in value.get("fighters",[]):
		var id:=int(row.id);current[id]=true
		if value.get("phase")!="build":continue
		if not old.has(id) and int(row.level)==1:
			summon_bursts[id]={"id":id,"owner":int(row.owner),"kind":row.kind,"cell":row.at.duplicate(),"start":now}
			reported_summon_phases.erase(id)
		elif old.has(id):
			var before:Dictionary=old[id]
			if int(row.level)>int(before.level) and row.kind==before.kind and int(row.owner)==int(before.owner) and int(row.home)==int(before.home):
				upgrade_bursts[id]={"id":id,"owner":int(row.owner),"cell":row.at.duplicate(),"level":int(row.level),"start":now}
				reported_upgrade_phases.erase(id);summon_bursts.erase(id);reported_summon_phases.erase(id)
	for id in upgrade_bursts.keys():
		if not current.has(id) or now-int(upgrade_bursts[id].start)>=UPGRADE_BURST_TICKS:upgrade_bursts.erase(id);reported_upgrade_phases.erase(id)
	for id in summon_bursts.keys():
		if not current.has(id) or now-int(summon_bursts[id].start)>=SUMMON_BURST_TICKS:summon_bursts.erase(id);reported_summon_phases.erase(id)

func effect(fx:Dictionary)->void:
	if fx.kind=="vanguard_heal":
		var a:=at(fx.origin);var b:=at(fx.target)
		if not visible(a,tile*1.5) and not visible(b,tile*1.5):return
		var life:=clampf(float(fx.time)/maxf(.001,float(fx.duration)),0,1)
		var ink:=Color("#b6ffb6")
		draw_line(a,b,Color("#e2ffb5",life*.3),tile*.23,true)
		draw_line(a,b,Color(ink,life),maxf(2.0,tile*.055),true)
		draw_arc(b,tile*(.20+(1.0-life)*.40),0,TAU,28,Color(ink,life),maxf(2.0,tile*.045),true)
		for i in range(5):
			var pos:=b+Vector2.from_angle(float(i)*TAU/5.0+life)*tile*.27
			draw_line(pos-Vector2(0,tile*.09),pos+Vector2(0,tile*.09),Color(ink,life),2,true)
		return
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
