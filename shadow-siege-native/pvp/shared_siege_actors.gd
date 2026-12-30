class_name SiegeSharedActors
extends Node2D
## Dynamic draw layer for the actual validated shared network frame.
## The ground/camera is separate; no client-side damage or score simulation.
const HERO_IDLE:Dictionary={"akira":"akira-painted","yuki":"yuki-painted","ren":"ren-painted","sora":"sora-hd-0","aiko":"aiko-hd-0","mira":"mira-hd-0","hana":"hana-hd-0"}
const HERO_ATTACK:Dictionary={"akira":"akira-swing","yuki":"yuki-cast","ren":"ren-hd","sora":"sora-hd","aiko":"aiko-hd","mira":"mira-hd","hana":"hana-hd"}
const HERO_SPELL:Dictionary={"akira":"dragon-spirit-vfx","yuki":"frost-mandala-vfx","ren":"storm-sigil-vfx","sora":"sora-gale-vfx","aiko":"aiko-beacon-vfx","mira":"mira-tide-vfx","hana":"hana-lotus-vfx"}
func hero_texture(guard:Dictionary)->Texture2D:
	var id:=str(guard.get("hero_id","akira"));var pose:=int(guard.get("pose",-1))
	if not HERO_IDLE.has(id):return null
	if pose>=0 and pose<4:
		if guard.get("mode","attack")=="relocation":return texture("%s-relocate-%d"%[id,pose])
		if guard.get("mode","attack")=="attack":return texture("%s-%d"%[HERO_ATTACK[id],pose])
	return texture(HERO_IDLE[id])
func spell_texture(fx:Dictionary)->Texture2D:
	var id:=str(fx.get("hero_spell",""))
	return texture(HERO_SPELL[id]) if fx.get("kind")=="skill" and HERO_SPELL.has(id) else null
var state:Dictionary={}
var routes:Array[PackedVector2Array]=[]
var board_rect:=Rect2()
var tile:float=0.0
var viewport_size:=Vector2.ZERO
var textures:Dictionary={}
var frame_count:int=0
var reported:Dictionary={}
var reported_owners:int=-1
const UPGRADE_BURST_TICKS:int=42
const SUMMON_BURST_TICKS:int=36
var upgrade_bursts:Dictionary={}
var reported_upgrade_phases:Dictionary={}
var summon_bursts:Dictionary={}
var reported_summon_phases:Dictionary={}
func setup(g:Dictionary)->void:
	routes.clear()
	for raw in g.routes:
		var route:=PackedVector2Array()
		for p in raw:route.append(Vector2(float(p[0]),float(p[1])))
		routes.append(route)
	state={};reported.clear();reported_owners=-1;upgrade_bursts.clear();reported_upgrade_phases.clear();summon_bursts.clear();reported_summon_phases.clear();queue_redraw()
func set_view(rect:Rect2,unit:float,view:Vector2)->void:
	if rect==board_rect and is_equal_approx(unit,tile) and viewport_size==view:return
	board_rect=rect;tile=unit;viewport_size=view;queue_redraw()
func set_frame(value:Dictionary)->void:
	capture_paid_tier_changes(value)
	state=value;frame_count+=1;queue_redraw()
## Derive only a visual celebration from a transition between genuine
## accepted server tower rows. Placement, repair, and reconnect snapshots
## without a previous matching tower are not upgrades.
func capture_paid_tier_changes(value:Dictionary)->void:
	if not value.has("team_size") or not state.has("team_size") or int(value.get("tick",-1))<int(state.get("tick",0)) or value.get("team")!=state.get("team") or value.get("seat")!=state.get("seat"):
		upgrade_bursts.clear();reported_upgrade_phases.clear();summon_bursts.clear();reported_summon_phases.clear();return
	var now:=int(value.tick)
	var old:Dictionary={};var current:Dictionary={}
	for row in state.get("towers",[]):old[int(row.id)]=row
	for row in value.get("towers",[]):
		var id:=int(row.id);current[id]=true
		if not old.has(id):
			if not value.get("finished",false) and int(row.level)==1:
				summon_bursts[id]={"id":id,"owner":int(row.owner),"cell":row.cell.duplicate(),"kind":row.kind,"start":now}
				reported_summon_phases.erase(id)
			continue
		var before:Dictionary=old[id]
		if int(row.level)>int(before.level) and row.cell==before.cell and row.kind==before.kind and int(row.owner)==int(before.owner):
			upgrade_bursts[id]={"id":id,"owner":int(row.owner),"cell":row.cell.duplicate(),"level":int(row.level),"start":now}
			reported_upgrade_phases.erase(id);summon_bursts.erase(id);reported_summon_phases.erase(id)
	for id in upgrade_bursts.keys():
		if not current.has(id) or now-int(upgrade_bursts[id].start)>=UPGRADE_BURST_TICKS:
			upgrade_bursts.erase(id);reported_upgrade_phases.erase(id)
	for id in summon_bursts.keys():
		if not current.has(id) or now-int(summon_bursts[id].start)>=SUMMON_BURST_TICKS:
			summon_bursts.erase(id);reported_summon_phases.erase(id)
func summon_burst_view(id:int)->Dictionary:
	if not summon_bursts.has(id) or state.is_empty():return {}
	var event:Dictionary=summon_bursts[id]
	var elapsed:=int(state.tick)-int(event.start)
	if elapsed<0 or elapsed>=SUMMON_BURST_TICKS:return {}
	var progress:=float(elapsed)/SUMMON_BURST_TICKS
	var view:=event.duplicate()
	view.merge({"progress":progress,"alpha":1.0-progress,"phase":clampi(floori(progress*3.0),0,2),"point":at(event.cell)})
	return view
func draw_summon_burst(id:int)->void:
	var event:=summon_burst_view(id)
	if event.is_empty():return
	var p:Vector2=event.point;var progress:float=event.progress;var alpha:float=event.alpha
	var ink:=SiegeSharedTerrain.COLORS[int(event.owner)]
	var r:=tile*(.88-progress*.45)
	draw_circle(p,tile*.42,Color(ink,.13*alpha),true,-1,true)
	draw_arc(p,r,0,TAU,30,Color(ink,.85*alpha),maxf(1.4,tile*.05),true)
	var sigil:=PackedVector2Array()
	for i in range(4):
		var d:=Vector2.from_angle(TAU*float(i)/3.0-PI*.5+progress*.30)
		sigil.append(p+d*r*.80)
	draw_polyline(sigil,Color(ink.lightened(.28),alpha*.68),maxf(1.2,tile*.035),true)
	for i in range(4):
		var d:=Vector2.from_angle(TAU*float(i)/4.0+PI*.25-progress*.5)
		var at:=p+d*r
		draw_line(at,at+d*tile*.16,Color("#ffe5bd",alpha),maxf(1.2,tile*.045),true)
	if OS.is_debug_build() and OS.has_feature("android") and reported_summon_phases.get(id,-1)!=int(event.phase):
		reported_summon_phases[id]=int(event.phase)
		print("SS_NATIVE_SHARED_SUMMON_FX_DRAW ",id," ",event.owner," ",event.kind," ",event.phase)
func upgrade_burst_view(id:int)->Dictionary:
	if not upgrade_bursts.has(id) or state.is_empty():return {}
	var event:Dictionary=upgrade_bursts[id]
	var elapsed:=int(state.tick)-int(event.start)
	if elapsed<0 or elapsed>=UPGRADE_BURST_TICKS:return {}
	var progress:=float(elapsed)/UPGRADE_BURST_TICKS
	var view:=event.duplicate()
	view.merge({"progress":progress,"alpha":1.0-progress,"phase":clampi(floori(progress*3.0),0,2),"point":at(event.cell)})
	return view
func draw_upgrade_burst(id:int)->void:
	var event:=upgrade_burst_view(id)
	if event.is_empty():return
	var p:Vector2=event.point;var progress:float=event.progress;var alpha:float=event.alpha
	var gold:=Color("#ffe0a1")
	var r:=tile*(.46+progress*.62)
	draw_circle(p,tile*.48,Color(gold,.10*alpha),true,-1,true)
	draw_arc(p,r,0,TAU,32,Color(gold,.9*alpha),maxf(1.4,tile*.055),true)
	draw_arc(p,r*.72,0,TAU,28,Color(SiegeSharedTerrain.COLORS[int(event.owner)],.72*alpha),maxf(1.2,tile*.035),true)
	for i in range(6):
		var d:=Vector2.from_angle(TAU*float(i)/6.0+progress*.45)
		var at:=p+d*r+Vector2(0,-tile*.23*progress)
		draw_line(at-d*tile*.10,at+d*tile*.08,Color(gold,alpha),maxf(1.2,tile*.04),true)
	var badge:=SiegeGuardianTierFX.badge_icon(event.level)
	var width:=clampf(tile*.70,24.0,58.0)
	var center:=p+Vector2(0,-tile*(.62+progress*.48))
	draw_texture_rect(badge,Rect2(center-Vector2(width*.5,width*.25),Vector2(width,width*.5)),false,Color(1,1,1,alpha))
	if OS.is_debug_build() and OS.has_feature("android") and reported_upgrade_phases.get(id,-1)!=int(event.phase):
		reported_upgrade_phases[id]=int(event.phase)
		print("SS_NATIVE_SHARED_UPGRADE_FX_DRAW ",id," ",event.owner," ",event.level," ",event.phase)
func texture(name:String)->Texture2D:
	if not textures.has(name):textures[name]=load("res://assets/"+name+".webp")
	return textures[name]
func guardian_texture(t:Dictionary)->Texture2D:
	var kind:=str(t.kind);var pose:=int(t.pose)
	if not SiegeRankedArena.PAINTED.has(kind):return null
	if pose>=0 and SiegeRankedArena.POSES.has(kind) and not (kind=="prism" and pose==0):
		return texture(str(SiegeRankedArena.POSES[kind])+"-%d"%pose)
	return texture(str(SiegeRankedArena.PAINTED[kind]))
func enemy_texture(e:Dictionary)->Texture2D:
	var kind:=str(e.kind)
	if kind=="sovereign":
		var pose:=int(e.get("ritual_pose",-1))
		return texture("jade-sovereign-ritual-%d"%pose) if pose>=0 else texture("jade-sovereign-painted")
	if kind=="hourglass":
		var pose:=int(e.get("action_pose",-1))
		return texture("hourglass-sprite-action-%d"%pose) if pose in [0,1,2,3] else texture("hourglass-sprite-painted")
	if kind=="leech":return texture("rune-leech-hd-0")
	if kind=="riftduelist":return texture("rift-duelist-walk-%d"%posmod(floori(float(e.get("progress",0))*8.0),4))
	if not SiegeRankedArena.ENEMY_POSES.has(kind):return null
	var family:=str(SiegeRankedArena.ENEMY_POSES[kind])
	if kind=="shield" and float(e.get("shield",0))<=0.0:family="sentinel-unwarded"
	var pose:=posmod(floori(float(e.get("progress",0))*8.0),4)
	return texture("%s-%d"%[family,pose])
func at(raw:Array)->Vector2:return board_rect.position+(Vector2(float(raw[0]),float(raw[1]))+Vector2(.5,.5))*tile
func visible(point:Vector2,radius:float)->bool:return Rect2(Vector2.ZERO,viewport_size).grow(radius).has_point(point)
func visible_tower_rows()->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	for t in state.get("towers",[]):
		if visible(at(t.cell),tile*1.2):rows.append(t)
	return rows
func visible_enemy_rows()->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	for e in state.get("enemies",[]):
		if visible(at(e.at),tile*1.4):rows.append(e)
	return rows
func actor(art:Texture2D,point:Vector2,body:float,face:int=1,tint:Color=Color.WHITE)->void:
	if art==null:return
	draw_set_transform(point,0,Vector2(face,1))
	draw_texture_rect(art,Rect2(-Vector2.ONE*body*.5,Vector2.ONE*body),false,tint)
	draw_set_transform(Vector2.ZERO)
func label_at(point:Vector2,caption:String,ink:Color,font_size:int)->void:
	var font:=ThemeDB.fallback_font;var width:=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	draw_string_outline(font,point-Vector2(width*.5,0),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,3,Color("#11111b"))
	draw_string(font,point-Vector2(width*.5,0),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,ink)
func draw_tower(t:Dictionary)->void:
	var point:=at(t.cell);var owner:=int(t.owner);var ink:=SiegeSharedTerrain.COLORS[owner];var yours:=owner==int(state.seat)
	draw_circle(point+Vector2(0,tile*.24),tile*.39,Color("#131522"))
	draw_arc(point+Vector2(0,tile*.24),tile*.38,0,TAU,26,Color(ink,.95 if yours else .68),maxf(1.3,tile*.055),true)
	draw_summon_burst(int(t.id))
	var body:=tile*(1.55 if t.kind=="prism" else 1.42)
	actor(guardian_texture(t),point-Vector2(0,tile*.10),body,int(t.face))
	# Exact original scalable tier art; owner remains a distinct colored
	# chip (team modes only), not a tiny mixed owner/level text string.
	SiegeGuardianTierFX.draw_seal(self,point,tile,t.level)
	if state.has("team_size"):
		var chip:=point+Vector2(-tile*.31,-tile*.34);var r:=maxf(5.0,tile*.13)
		draw_circle(chip,r,Color("#151424"));draw_arc(chip,r,0,TAU,20,ink,maxf(1.2,tile*.028),true)
		label_at(chip+Vector2(0,r*.36),str(owner+1),ink,maxi(9,roundi(r*1.4)))
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="tier:%d:%d"%[owner,int(t.level)]
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_SHARED_TIER_DRAW ",owner," ",int(t.level))
	draw_upgrade_burst(int(t.id))
	if t.has("cue"):
		var alpha:=clampf(float(t.cue[1])/.5,0.0,1.0)
		draw_arc(point,tile*(.47+(1.0-alpha)*.23),0,TAU,28,Color(ink,alpha),maxf(1.2,tile*.055),true)
func enemy_face(e:Dictionary)->int:
	var lane:=int(e.get("lane",0))
	if lane<0 or lane>=routes.size():return 1
	var route:=routes[lane];var step:=clampi(floori(float(e.get("progress",0))),0,route.size()-2)
	for i in range(step,-1,-1):
		var d:=route[i+1]-route[i]
		if absf(d.x)>.001:return -1 if d.x<0 else 1
	return 1
func draw_enemy(e:Dictionary)->void:
	var point:=at(e.at);var abyssal:bool=e.get("abyssal_oracle",false);var crown:bool=e.get("crown_boss",false);var boss:bool=abyssal or crown or e.kind in ["sovereign","tempest","archivist"];var body:=tile*(2.1 if abyssal or crown else (1.75 if boss else 1.28))
	draw_circle(point+Vector2(0,tile*.16),tile*(.46 if boss else .30),Color("#34202a"))
	if e.get("sent",false):draw_arc(point,tile*.48,0,TAU,24,Color("#ffbe68"),maxf(1.6,tile*.055),true)
	if float(e.shield)>0:draw_arc(point,tile*(.61 if boss else .39),0,TAU,25,Color("#a4d9ff"),maxf(1.3,tile*.045),true)
	if boss and int(e.get("ritual_pose",-1))>=0:
		var pulse:=1.0-clampf(float(e.ritual_left)/2.6,0.0,1.0)
		draw_arc(point,tile*(.74+pulse*.55),0,TAU,40,Color(.67,1.0,.78,.65),maxf(2.0,tile*.07),true)
	actor(enemy_texture(e),point,body,enemy_face(e),Color("#c7ecff") if e.frozen else Color.WHITE)
	if OS.is_debug_build() and OS.has_feature("android"):
		if boss and not reported.has("boss"):reported.boss=true;print("SS_NATIVE_SHARED_DRAW_BOSS ",int(e.id))
		if e.get("sent",false) and not reported.has("sent"):reported.sent=true;print("SS_NATIVE_SHARED_DRAW_SENT ",str(e.kind)," ",int(e.lane))
	var bar_width:=tile*(1.0 if boss else .68);var bar_height:=maxf(3.0,tile*.075)
	var bar:=Rect2(point-Vector2(bar_width*.5,body*.47),Vector2(bar_width,bar_height))
	draw_rect(bar,Color("#281628"));draw_rect(Rect2(bar.position,Vector2(bar.size.x*clampf(float(e.hp)/float(e.max_hp),0,1),bar_height)),Color("#df6d93") if boss else Color("#9ee7a6"))
func draw_projectile(p:Dictionary)->void:
	var tip:=at(p.at);var previous:=at(p.previous)
	if not visible(tip,tile):return
	var motion:=tip-previous
	if motion.length_squared()<.0001:motion=at(p.target)-at(p.origin)
	if motion.length_squared()<.0001:motion=Vector2.RIGHT
	var ink:=Color("#99eaff") if p.kind=="frost" else Color("#ffab68") if p.kind=="flame" else Color("#ffdf9a")
	var art:Texture2D=SiegeRankedArena.PROJECTILE_ART[p.kind]
	var length:=tile*.85;var height:=length*float(art.get_height())/float(art.get_width())
	draw_line(previous,tip,Color(ink,.68),maxf(1.0,tile*.045),true)
	draw_set_transform(tip,motion.angle())
	draw_texture_rect(art,Rect2(Vector2(-length*.90,-height*.5),Vector2(length,height)),false)
	draw_set_transform(Vector2.ZERO)
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="arrow:"+str(p.kind)
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_SHARED_DRAW_ARROW ",str(p.kind))
func effect(fx:Dictionary)->void:
	var from:=at(fx.origin);var target:=at(fx.target)
	if not visible(from,tile*3) and not visible(target,tile*3):return
	var alpha:=clampf(float(fx.time)/float(fx.duration),0.0,1.0);var ink:=Color.from_string(str(fx.color),Color("#ffc590"))
	var spell:=spell_texture(fx)
	if spell!=null:
		var radius:=tile*float(fx.radius);var width:=radius*(1.2+.88*(1-alpha))
		draw_circle(target,radius,Color(ink,alpha*.10),true,-1.0,true)
		draw_set_transform(target,(1-alpha)*1.1)
		draw_texture_rect(spell,Rect2(-Vector2.ONE*width*.5,Vector2.ONE*width),false,Color(1,1,1,alpha))
		draw_set_transform(Vector2.ZERO)
		draw_arc(target,radius,0,TAU,48,Color(ink,alpha*.7),maxf(1.4,tile*.05),true)
		for p in fx.get("contacts",[]):draw_circle(at(p),tile*.13,Color(ink,alpha),true,-1.0,true)
		if OS.is_debug_build() and OS.has_feature("android") and not reported.has("spell:"+str(fx.hero_spell)):
			reported["spell:"+str(fx.hero_spell)]=true;print("SS_NATIVE_CUSTOM_HERO_SPELL_DRAW ",fx.hero_spell," ",fx.get("contacts",[]).size())
	elif fx.kind=="shrine_hit":
		var impact:=shrine_impact_marker(fx)
		if not impact.is_empty():draw_shrine_breach(impact)
		else:draw_arc(target,tile*(.65+(1.0-alpha)*.65),0,TAU,34,Color("#ff856d",alpha),maxf(2.0,tile*.07),true)
	elif fx.kind in ["prism_beam","thunder_cast","thunder_jump"]:
		var beam:=guardian_beam_marker(fx)
		if not beam.is_empty():draw_guardian_beam(beam)
	elif fx.kind in ["glacier_strike","tide_pulse"]:
		var surface:=guardian_surface_marker(fx)
		if not surface.is_empty():draw_guardian_surface(surface)
	elif float(fx.radius)>0.01:
		draw_arc(target,tile*float(fx.radius)*(.75+(1-alpha)*.25),0,TAU,28,Color(ink,alpha*.8),maxf(1.5,tile*.045),true)
	else:
		draw_line(from,target,Color(ink,alpha*.65),maxf(1.3,tile*.045),true)
		draw_circle(target,tile*.15,Color(ink,alpha),true,-1.0,true)
# Cooperative heroes are actual seat-projected actors. Offset only
# overlapping sprites, never the battle coordinate or effect endpoint.
func draw_hero(guard:Dictionary,offset:Vector2=Vector2.ZERO,coop:bool=false)->void:
	var actual:=at(guard.at);var guardian_at:=actual+offset
	if not visible(guardian_at,tile*1.4):return
	if guard.get("mode","")=="relocation":
		var trace:=PackedVector2Array()
		for p in guard.get("relocation_route",[]):trace.append(at(p))
		if trace.size()>1:draw_polyline(trace,Color(.63,.9,1.0,clampf(float(guard.relocation_time)/.42,0,1)*.42),maxf(1.2,tile*.06),true)
	if coop:
		var owner:=int(guard.owner);var ink:=SiegeSharedTerrain.COLORS[owner];var own:=owner==int(state.seat)
		draw_circle(guardian_at+Vector2(0,tile*.25),tile*.34,Color("#121621"))
		draw_arc(guardian_at+Vector2(0,tile*.25),tile*.34,0,TAU,28,Color(ink,.98 if own else .65),maxf(1.3,tile*.045),true)
		label_at(guardian_at+Vector2(0,tile*.66),"YOU" if own else "P%d"%[owner+1],ink,maxi(10,roundi(tile*.22)))
	actor(hero_texture(guard),guardian_at,tile*(1.29 if coop else 1.48),int(guard.face))
	if OS.is_debug_build() and OS.has_feature("android") and guard.has("hero_id"):
		var key:="hero:%s:%s"%[str(guard.hero_id),str(guard.mode)]
		if not reported.has(key):
			reported[key]=true;print("SS_NATIVE_CUSTOM_HERO_DRAW ",guard.hero_id," ",guard.mode," ",int(guard.pose))
		if coop:
			var seat_key:="coop:%d:%s"%[int(guard.owner),str(guard.mode)]
			if not reported.has(seat_key):
				reported[seat_key]=true;print("SS_NATIVE_COOP_HERO_DRAW ",int(guard.owner)," ",guard.hero_id," ",guard.mode," ",int(guard.pose))
## Actual gate events are from accepted snapshots of queued wave spawns;
## generic summons and static portals never invent a pulse.
func gate_fx_markers()->Array[Dictionary]:
	var markers:Array[Dictionary]=[]
	for g in state.get("gate_pulses",[]):
		var lane:=int(g[0])
		if lane<0 or lane>=routes.size() or routes[lane].is_empty():continue
		var phase:=SiegeSharedEventFX.phase(float(g[1]),SiegeBattle.GATE_SPAWN_PULSE_TIME)
		if phase.is_empty():continue
		var gate:=routes[lane][0]
		phase.merge({"lane":lane,"gate":gate,"point":at([gate.x,gate.y])})
		markers.append(phase)
	return markers
func draw_gate_spawn(marker:Dictionary)->void:
	var p:Vector2=marker.point
	if not visible(p,tile*1.3):return
	var lane:=int(marker.lane);var age:=float(marker.progress);var alpha:=float(marker.alpha)
	var ink:=SiegeSharedTerrain.COLORS[lane]
	var radius:=tile*(.43+.54*age)
	var outer:=tile*(.54+.62*age)
	# A brief luminous core, expanding shock ring and rotating split sigil.
	# Eight bounded sparks are driven entirely by the same real event age.
	draw_circle(p,tile*.44,Color(ink,.16*alpha),true,-1.0,true)
	draw_arc(p,radius,0,TAU,40,Color(ink,.90*alpha),maxf(1.8,tile*.09),true)
	draw_arc(p,outer,0,TAU,40,Color(ink,.34*alpha),maxf(1.2,tile*.037),true)
	var gap:=PI*.20;var spin:=age*PI*.8
	for half in range(2):
		var from:=spin+PI*half+gap;var to:=spin+PI*(half+1)-gap
		draw_arc(p,tile*(.38+.24*age),from,to,18,Color(ink.lightened(.35),alpha),maxf(1.5,tile*.045),true)
	for i in range(8):
		var d:=Vector2.from_angle(TAU*float(i)/8.0+spin*.33)
		var a:=p+d*(radius+tile*.05);var z:=p+d*(radius+tile*(.11+.14*age))
		draw_line(a,z,Color(ink.lightened(.30),alpha*.78),maxf(1.2,tile*.035),true)
		if i%2==0:draw_circle(z,maxf(1.4,tile*.045),Color(1,1,1,alpha*.72),true,-1,true)
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="gate_fx:%d:%d"%[lane,int(marker.phase)]
		if not reported.has(key):
			reported[key]=true
			print("SS_NATIVE_SHARED_GATE_FX_DRAW ",lane," ",int(marker.phase)," ",int(marker.gate.x)," ",int(marker.gate.y))
func guardian_beam_marker(fx:Dictionary)->Dictionary:
	var kind:=str(fx.get("kind",""))
	if kind not in ["prism_beam","thunder_cast","thunder_jump"] or tile<=0:return {}
	var phase:=SiegeSharedEventFX.phase(float(fx.get("time",0)),float(fx.get("duration",0)))
	if phase.is_empty():return {}
	var origin:=at(fx.origin);var target:=at(fx.target)
	var points:=SiegeSharedEventFX.beam_points(kind,origin,target,tile,float(phase.alpha))
	if points.size()<2:return {}
	phase.merge({"kind":kind,"origin":origin,"target":target,"points":points})
	return phase
func draw_guardian_beam(beam:Dictionary)->void:
	var points:PackedVector2Array=beam.points;var z:Vector2=beam.target
	var alpha:=float(beam.alpha);var age:=float(beam.progress);var kind:=str(beam.kind)
	if kind=="prism_beam":
		draw_polyline(points,Color(.24,.88,.77,alpha*.34),tile*.29,true)
		draw_polyline(points,Color("#8af6dc",alpha),maxf(2.6,tile*.105),true)
		draw_polyline(points,Color(1,1,1,alpha),maxf(1.4,tile*.035),true)
		draw_circle(z,tile*(.10+.18*age),Color("#c7ffec",alpha*.64),true,-1,true)
		draw_arc(z,tile*(.13+.23*age),0,TAU,24,Color("#e2fff7",alpha),maxf(1.3,tile*.035),true)
	else:
		draw_polyline(points,Color(1,.55,.12,alpha*.36),tile*.22,true)
		draw_polyline(points,Color(1,.86,.30,alpha),maxf(2.3,tile*.075),true)
		draw_polyline(points,Color(1,.98,.80,alpha),maxf(1.25,tile*.03),true)
		draw_circle(z,tile*(.055+.07*age),Color(1,.94,.52,alpha),true,-1,true)
	# Four tiny contact sparks around the exact target; purely visual.
	var tint:=Color("#b9ffed") if kind=="prism_beam" else Color("#fff0ad")
	for i in range(4):
		var d:=Vector2.from_angle(TAU*float(i)/4.0+age*.7)
		draw_line(z+d*tile*(.08+.12*age),z+d*tile*(.15+.21*age),Color(tint,alpha*.76),maxf(1.0,tile*.027),true)
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="guardian_beam:"+kind
		if not reported.has(key):
			reported[key]=true;print("SS_NATIVE_SHARED_GUARDIAN_FX_DRAW ",kind)
## Original shared guardian art aligned with actual server/local contact,
## and the actual Tide radius, never new targets or simulated damage.
func guardian_surface_marker(fx:Dictionary)->Dictionary:
	var kind:=str(fx.get("kind",""))
	if kind not in ["glacier_strike","tide_pulse"] or tile<=0:return {}
	var phase:=SiegeSharedEventFX.phase(float(fx.get("time",0)),float(fx.get("duration",0)))
	if phase.is_empty():return {}
	var radius:=float(fx.get("radius",0))
	if kind=="tide_pulse" and radius<=0:return {}
	var origin:=at(fx.origin);var target:=at(fx.target);var direction:=(target-origin).normalized()
	if direction==Vector2.ZERO:direction=Vector2.RIGHT
	phase.merge({"kind":kind,"art":"glacier-slash-vfx" if kind=="glacier_strike" else "tide-pulse-painted","origin":origin,"target":target,"direction":direction,"radius":radius})
	return phase
func draw_guardian_surface(marker:Dictionary)->void:
	var art:=texture(marker.art)
	if art==null:return
	var a:Vector2=marker.origin;var z:Vector2=marker.target;var d:Vector2=marker.direction
	var alpha:=float(marker.alpha);var age:=float(marker.progress);var kind:=str(marker.kind)
	if kind=="glacier_strike":
		var width:=maxf(tile*1.25,minf(a.distance_to(z)*1.5,tile*2.8))*(1.0+age*.15)
		draw_set_transform(z-d*width*.20,d.angle()+PI*.75)
		draw_texture_rect(art,Rect2(-Vector2.ONE*width*.5,Vector2.ONE*width),false,Color(1,1,1,alpha))
		draw_set_transform(Vector2.ZERO)
		draw_circle(z,tile*(.07+.09*age),Color("#bcefff",alpha*.60),true,-1,true)
		for i in range(3):
			var ray:=d.rotated((float(i)-1.0)*.65)
			draw_line(z+ray*tile*.06,z+ray*tile*(.19+.16*age),Color("#dcf5ff",alpha*.8),maxf(1.3,tile*.031),true)
	else:
		var radius:=float(marker.radius)*tile
		var start:=a+d*minf(tile*.40,a.distance_to(z)*.35)
		draw_line(start,z,Color(.29,.75,.97,alpha*.27),tile*.20,true)
		draw_line(start,z,Color(.69,.96,1.0,alpha),maxf(1.7,tile*.045),true)
		var width:=radius*2.0*(.20+.80*age)
		draw_texture_rect(art,Rect2(z-Vector2.ONE*width*.5,Vector2.ONE*width),false,Color(1,1,1,alpha*.83))
		draw_arc(z,radius,0,TAU,36,Color(.49,.88,1.0,alpha*.58),maxf(1.5,tile*.044),true)
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="guardian_surface:"+kind
		if not reported.has(key):reported[key]=true;print("SS_NATIVE_SHARED_GUARDIAN_FX_DRAW ",kind)
func arrival_fx_markers()->Array[Dictionary]:
	var markers:Array[Dictionary]=[]
	for arrival in state.get("arrivals",[]):
		var phase:=SiegeSharedEventFX.phase(float(arrival.time),SiegeBattle.BOSS_ARRIVAL_TIME)
		if phase.is_empty():continue
		phase.merge({"id":int(arrival.id),"kind":str(arrival.kind),"lane":int(arrival.lane),"point":at(arrival.at)})
		markers.append(phase)
	return markers
func draw_boss_arrival(marker:Dictionary)->void:
	var p:Vector2=marker.point
	if not visible(p,tile*2.1):return
	var age:=float(marker.progress);var alpha:=float(marker.alpha)
	var hot:=Color("#fff2c2");var amber:=Color("#ffcf74")
	var r:=tile*(.48+age*1.03);var outer:=tile*(.7+age*1.17)
	# A real boss manifesting event, drawn behind the actual painted boss.
	draw_circle(p,tile*.60,Color(amber,alpha*.11),true,-1.0,true)
	draw_arc(p,r,0,TAU,48,Color(amber,alpha*.94),maxf(2.0,tile*.09),true)
	draw_arc(p,outer,0,TAU,48,Color(amber,alpha*.34),maxf(1.5,tile*.045),true)
	for i in range(8):
		var d:=Vector2.from_angle(TAU*i/8.0+age*.45)
		var n:=d.orthogonal()*tile*.075
		var a:=p+d*(r+tile*.04);var z:=p+d*(outer+tile*.12)
		draw_colored_polygon(PackedVector2Array([a-n,z,a+n]),Color(hot,alpha*.83))
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="arrival:%d:%d"%[int(marker.id),int(marker.phase)]
		if not reported.has(key):
			reported[key]=true
			print("SS_NATIVE_SHARED_BOSS_ARRIVAL_FX_DRAW ",marker.kind," ",marker.lane," ",int(marker.phase))
func shrine_impact_marker(fx:Dictionary)->Dictionary:
	if fx.get("kind")!="shrine_hit" or int(fx.get("loss",0))<=0:return {}
	var phase:=SiegeSharedEventFX.phase(float(fx.get("time",0)),float(fx.get("duration",0)))
	if phase.is_empty():return {}
	phase.merge({"loss":int(fx.loss),"point":at(fx.target)})
	return phase
func draw_shrine_breach(marker:Dictionary)->void:
	var p:Vector2=marker.point;var age:=float(marker.progress);var alpha:=float(marker.alpha)
	if not visible(p,tile*2.0):return
	var coral:=Color("#ff866c");var hot:=Color("#ffd7a1")
	var inner:=tile*(.47+.54*age);var outer:=tile*(.66+.82*age)
	draw_circle(p,tile*.58,Color(coral,alpha*.18),true,-1.0,true)
	draw_arc(p,inner,0,TAU,40,Color(hot,alpha*.92),maxf(2.0,tile*.075),true)
	draw_arc(p,outer,0,TAU,40,Color(coral,alpha),maxf(1.5,tile*.055),true)
	for i in range(6):
		var d:=Vector2.from_angle(TAU*i/6.0+.19);var n:=d.orthogonal()
		var a:=p+d*(inner+tile*.04);var b:=a+d*tile*.13+n*tile*.07;var z:=p+d*(outer+tile*.10)
		draw_polyline(PackedVector2Array([a,b,z]),Color(coral,alpha*.82),maxf(1.5,tile*.04),true)
		draw_circle(z,maxf(1.4,tile*.045),Color(hot,alpha*.8),true,-1,true)
	label_at(p-Vector2(0,tile*(.86+.32*age)),"-%d"%int(marker.loss),Color("#ffad91"),maxi(13,roundi(tile*.32)))
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="breach:%d"%int(marker.phase)
		if not reported.has(key):
			reported[key]=true
			print("SS_NATIVE_SHARED_SHRINE_BREACH_FX_DRAW ",int(marker.loss)," ",int(marker.phase))
func _draw()->void:
	if tile<=0 or state.is_empty():return
	for marker in gate_fx_markers():draw_gate_spawn(marker)
	# Actual team-only tactical signals, never a rival position.
	for ping in state.get("pings",[]):
		var gate:=routes[int(ping.gate)][0];var p:=at([gate.x,gate.y])
		if not visible(p,tile*1.7):continue
		var alpha:=clampf(float(ping.left)/float(SiegeSharedMatch.PING_DURATION),0,1)
		var ink:=SiegeSharedTerrain.COLORS[int(ping.seat)]
		draw_arc(p,tile*(.7+.22*(1-alpha)),0,TAU,36,Color(ink,.55+.45*alpha),maxf(2.0,tile*.055),true)
		label_at(p-Vector2(0,tile*.92),"P%d %s"%[int(ping.seat)+1,str(ping.kind).to_upper()],ink,maxi(12,roundi(tile*.24)))
		if OS.is_debug_build() and OS.has_feature("android"):
			var key:="signal:%d:%s:%d"%[int(ping.seat),ping.kind,int(ping.gate)]
			if not reported.has(key):reported[key]=true;print("SS_NATIVE_SHARED_SIGNAL_DRAW ",int(ping.seat)," ",ping.kind," ",int(ping.gate))
	var visible_towers:=visible_tower_rows()
	for t in visible_towers:draw_tower(t)
	if OS.is_debug_build() and OS.has_feature("android"):
		var owners:Dictionary={}
		for t in visible_towers:owners[int(t.owner)]=true
		if owners.size()!=reported_owners:
			reported_owners=owners.size();print("SS_NATIVE_SHARED_DRAW_OWNERS ",reported_owners)
	for marker in arrival_fx_markers():draw_boss_arrival(marker)
	for e in visible_enemy_rows():draw_enemy(e)
	if state.get("heroes") is Array:
		for row in state.heroes:
			var same:Array=[]
			for other in state.heroes:
				if other.at==row.at:same.append(int(other.owner))
			var index:=same.find(int(row.owner));var offset:=Vector2.ZERO
			if same.size()>1:offset=Vector2.from_angle(TAU*float(index)/float(same.size())-PI*.5)*tile*.26
			draw_hero(row,offset,true)
	else:draw_hero(state.shrine_guardian)
	for fx in state.defeats:
		var point:=at(fx.at);var alpha:=clampf(float(fx.time)/float(fx.duration),0.0,1.0)
		if visible(point,tile*1.4):
			var ghost:Dictionary=fx.duplicate();ghost["progress"]=0.0;ghost["shield"]=0.0;ghost["ritual_pose"]=-1
			actor(enemy_texture(ghost),point+Vector2(0,-tile*.28*(1.0-alpha)),tile*(1.7 if fx.boss else 1.2),1,Color(1,1,1,alpha*.7))
			draw_arc(point,tile*(.18+(1-alpha)*.55),0,TAU,25,Color("#ffd5a5",alpha),maxf(1.0,tile*.04),true)
	for p in state.projectiles:draw_projectile(p)
	for fx in state.effects:effect(fx)
