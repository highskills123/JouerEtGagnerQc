class_name SiegeRankedArena
extends Control
## Presentation of authoritative WebSocket snapshots. Never runs a battle
## clock, attacks, kills, scoring, or resource changes on the client.
signal tile_pressed(cell:Vector2i)
signal pan_requested(delta:Vector2)
signal camera_gesture_finished
signal snapshot_changed
var camera_touch:bool=false
var reported_skill_ring:String=""
var reported_gate_callout:String=""
var online_observer:bool=false
var online_projectile_draw_seat:int=-1
var reported_shrine_approach:int=-1
var guardian_tier_reported:Dictionary={}
var prism_hd_pose_reported:Dictionary={}
const SHRINE_ALERT_STEPS:float=2.0
var shrine_approach_cache:Dictionary={}
var shrine_near_enemy_cache:Dictionary={}
var shrine_approach_rebuilds:int=0
const TEAM_PING_KINDS:Array[String]=["gate_a","gate_b","need_aid","nice_defense"]
var camera_pointer:int=-2 # -2 none, -1 mouse, >=0 screen touch
var camera_dragged:bool=false
var camera_delta:=Vector2.ZERO
const CAMERA_DRAG_THRESHOLD:float=9.0
const GUARDIAN_ATLAS=preload("res://assets/td-guardian-atlas.svg")
const ENEMY_ATLAS=preload("res://assets/td-enemy-atlas.svg")
const DRAGON_RING_ART=preload("res://assets/fx/dragon-ring-balanced.svg")
const GATE_PULSE_ART=preload("res://assets/fx/gate-spawn-pulse.svg")
const PROJECTILE_ART={"spirit":preload("res://assets/arrow-projectile-hd.webp"),"frost":preload("res://assets/frost-bolt-hd.webp"),"flame":preload("res://assets/flame-bolt-hd.webp") }
const ENEMY_POSES={"titan":"obsidian-titan-walk","warden":"lantern-warden-float","hound":"eclipse-hound-walk","scout":"shadow-walk","swift":"wisp-float","armor":"oni-walk","shield":"sentinel-walk","healer":"shaman-walk","scarab":"scarab-walk"}
const PAINTED={"blade":"blade-guardian-painted","spirit":"spirit-archer-painted","frost":"frost-mage-painted","flame":"ember-witch-painted","prism":"prism-scribe-hd","thunder":"thunder-hd-0","tide":"tide-hd-0","glacier":"glacier-swing-0"}
const POSES={"blade":"blade-swing","spirit":"spirit-draw","frost":"frost-cast","flame":"ember-cast","prism":"prism-cast-hd","thunder":"thunder-hd","tide":"tide-hd","glacier":"glacier-swing"}
# Exact imported alpha bounds plus the original five-pixel padding.
# Verified against the current art by the roster crop smoke test.
const ROSTER_CROPS={
	"blade":[768,Rect2(206,183,355,540)],
	"frost":[768,Rect2(189,160,389,563)],
	"spirit":[768,Rect2(98,145,645,586)],
	"flame":[768,Rect2(20,108,685,658)],
	"prism":[768,Rect2(35,42,682,725)],
	"tide":[768,Rect2(188,149,392,596)],
	"glacier":[640,Rect2(7,28,626,605)],
	"thunder":[768,Rect2(151,15,466,730)]
}
var catalog:Dictionary={}
var visual_quality:String="cinematic"
var routes:Array[Array]=[]
var blocked:Dictionary={}
var state:Dictionary={}
var selected:Vector2i=Vector2i(-1,-1)
var build_hint_kind:String=""
var build_pads:Array[Vector2i]=[]
var build_candidate_key:Array=[]
var build_candidate_recompute_count:int=0
var build_overlay:SiegeRankedBuildOverlay
var cached:Dictionary={}
var terrain:SiegeRankedTerrain
var dynamic_draw_count:int=0
var move_reported:Dictionary={}
# Rendering can lag behind several accepted network snapshots on a cold
# mobile GPU. Keep the actual accepted relocation as presentation only,
# rather than dropping the whole motion before its first rendered frame.
var visible_relocation:Dictionary={}
var relocation_drawn:bool=false
var relocation_remaining:float=0.0
var range_reported:Dictionary={}
var upgrade_range_reported:Dictionary={}
var titan_shield_memory:Dictionary={}
var ward_source_counts:Dictionary={}
var ward_reported:Dictionary={}
var titan_reported:Dictionary={}
var titan_fractured_reported:Dictionary={}
var arrival_reported:Dictionary={}
var ritual_arrival_reported:Dictionary={}
var tempest_draw_phase:Dictionary={}
var chronarch_draw_phase:Dictionary={}
var titan_shatters:Array[Dictionary]=[]
var titan_family_queued:bool=false
var ritual_family_queued:Dictionary={}
var ritual_family_ready:Dictionary={}
var cog_queued:bool=false
var hourglass_queued:bool=false
var hourglass_phase_reported:Dictionary={}
var cog_guard_state:Dictionary={}
var guardian_fx_reported:Dictionary={}
var shrine_impact_reported:bool=false
var shrine_health_reported:Dictionary={}
var facing_reported:Dictionary={}
var guardian_cue_reported:Dictionary={}
var defeat_reported:Dictionary={}
var gate_pulse_reported:Dictionary={}
var final_visual_active:bool=false
var final_visual_rows:Array=[]
var final_shrine_rows:Array=[]
var final_visual_reported:bool=false
var guardian_fx_queued:Dictionary={}
var team_aid_drawn_tick:int=-1
const TITAN_SHATTER_TICKS:int=18
func cinematic_fx()->bool:return visual_quality!="balanced"
func defeat_mote_count(boss:bool)->int:return (10 if boss else 5) if cinematic_fx() else (4 if boss else 2)
func spell_contact_budget()->int:return 6 if cinematic_fx() else 3
func setup(data:Dictionary,arena_ruleset:String=SiegeRankedDuel.RULESET)->void:
	assert(arena_ruleset in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET])
	catalog=data
	build_candidate_key.clear()
	var realm:int=13 if arena_ruleset==SiegeRankedDuel.CLOCKWORK_RULESET else (2 if arena_ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET else (1 if arena_ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET else 0))
	var layout:=SiegeBattle.new(catalog,realm,"normal","akira")
	if arena_ruleset==SiegeRankedDuel.CLOCKWORK_RULESET:layout.configure_clockwork_competitive()
	elif arena_ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET:layout.configure_thunderforge_trial()
	elif arena_ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET:layout.configure_moonbridge_trial()
	else:layout.configure_crossroads_trial()
	routes=[layout.path,layout.alternate_path]
	blocked=layout.blocked_cells.duplicate()
	custom_minimum_size=Vector2(0,410)
	clip_contents=true
	mouse_filter=Control.MOUSE_FILTER_STOP
	terrain=SiegeRankedTerrain.new();add_child(terrain);terrain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);terrain.setup(routes,blocked,arena_ruleset)
	build_overlay=SiegeRankedBuildOverlay.new();add_child(build_overlay);build_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	prewarm_effects.call_deferred()
func prewarm_effects()->void:
	# Actual fixed ranked hero only; no extra art on Home/lobby.
	texture("dragon-spirit-vfx");texture("sword-slash-hd")
	for i in range(4):texture("akira-relocate-%d"%i)
func reset_observed_board()->void:
	# Enemy/tower IDs are local to one board. Never interpret a new
	# teammate's same ID as a shield break or retained effect.
	clear_visible_relocation();state={};titan_shield_memory.clear();titan_shatters.clear();ward_source_counts.clear()
	cog_guard_state.clear();arrival_reported.clear();ritual_arrival_reported.clear()
	final_visual_active=false;final_visual_rows.clear();final_shrine_rows.clear()
	build_candidate_key.clear();selected=Vector2i(-1,-1);build_hint_kind=""
	team_aid_drawn_tick=-1;reported_skill_ring="";reported_gate_callout="";online_projectile_draw_seat=-1;reported_shrine_approach=-1;shrine_approach_cache.clear();shrine_near_enemy_cache.clear();guardian_tier_reported.clear();prism_hd_pose_reported.clear()
	snapshot_changed.emit()
func clear_visible_relocation()->void:
	visible_relocation.clear();relocation_drawn=false;relocation_remaining=0.0
func retain_visible_relocation(value:Dictionary)->void:
	var hero:Dictionary=value.get("hero",{})
	if hero.is_empty() or value.get("phase") not in ["build","wave"] or bool(value.get("finished",false)):
		clear_visible_relocation();return
	if int(hero.get("pose",-1))>=0:
		clear_visible_relocation();return
	var target:=Vector2i(int(hero.get("x",-1)),int(hero.get("y",-1)))
	if not visible_relocation.is_empty() and target!=Vector2i(int(visible_relocation.target[0]),int(visible_relocation.target[1])):
		clear_visible_relocation()
	var move:Dictionary=hero.get("movement",{})
	if move.is_empty():return
	var old:Dictionary=state.get("hero",{}).get("movement",{})
	if not old.is_empty() and old.origin==move.origin and old.target==move.target:return
	# The existing authoritative route and actual target are the only source
	# for the animation. Never infer an action from an unrelated position.
	if Vector2i(int(move.target[0]),int(move.target[1]))!=target:return
	visible_relocation=move.duplicate(true)
	relocation_remaining=SiegeBattle.HERO_RELOCATION_FX_TIME
	relocation_drawn=false
func projected_hero_movement(hero:Dictionary)->Dictionary:
	if visible_relocation.is_empty() or int(hero.get("pose",-1))>=0:return hero
	var result:=hero.duplicate()
	var move:=visible_relocation.duplicate()
	move.duration=SiegeBattle.HERO_RELOCATION_FX_TIME
	move.time=relocation_remaining
	move.pose=clampi(floori((1.0-relocation_remaining/float(move.duration))*4.0+.00001),0,3)
	result.movement=move
	return result
func advance_visible_relocation(dt:float)->void:
	if visible_relocation.is_empty() or not relocation_drawn:return
	# Never age an unseen pose during a dropped/long render frame. At most
	# one pose interval per rendered frame, and do not replay gameplay.
	relocation_remaining=maxf(0.0,relocation_remaining-minf(dt,SiegeBattle.HERO_RELOCATION_FX_TIME/4.0))
	relocation_drawn=false
	if relocation_remaining<=0.0001:clear_visible_relocation()
	queue_redraw()
func apply_snapshot(value:Dictionary)->void:
	if not state.is_empty() and int(value.get("seat",-1))!=int(state.get("seat",-1)):reset_observed_board()
	var incoming_tick:=int(value.get("tick",0))
	var previous_tick:=int(state.get("tick",-1))
	if incoming_tick>=previous_tick:
		update_titan_shatters(value)
	retain_visible_relocation(value)
	state=value
	refresh_shrine_approach_cache()
	if not titan_family_queued and value.get("phase")=="build":
		for warning in value.get("forecast",[]):
			if warning.get("type")=="titan":
				titan_family_queued=true;prewarm_titan_art.call_deferred();break
	if value.get("phase")=="build":
		for warning in value.get("forecast",[]):
			var kind:=str(warning.get("type",""))
			if kind=="cog" and not cog_queued:
				cog_queued=true;prewarm_cog_art.call_deferred()
			if kind=="hourglass" and not hourglass_queued:
				hourglass_queued=true;prewarm_hourglass_art.call_deferred()
			if kind in ["tempest","chronarch"] and not ritual_family_queued.has(kind):
				ritual_family_queued[kind]=true
				prewarm_ritual_art.call_deferred(kind)
	for tower in value.get("towers",[]):
		var key:String={"glacier":"glacier-slash-vfx","tide":"tide-pulse-painted"}.get(str(tower.kind),"")
		if not key.is_empty() and not guardian_fx_queued.has(key):
			guardian_fx_queued[key]=true;texture.call_deferred(key)
	refresh_cached_build_pads()
	ward_source_counts.clear()
	for link in value.get("ward_links",[]):
		var source:=int(link.from_id)
		ward_source_counts[source]=int(ward_source_counts.get(source,0))+1
	queue_redraw()
	snapshot_changed.emit()
func warden_visual(e:Dictionary)->Dictionary:
	if e.get("kind")!="warden":return {}
	var state_name:=str(e.get("ward_state",""))
	var n:=int(ward_source_counts.get(int(e.id),0))
	if n>0:return {"status":"linked","count":n}
	if state_name in ["frozen","muted"]:return {"status":state_name,"count":0}
	return {"status":"idle","count":0}
func cog_guard_visual(e:Dictionary)->bool:
	return e.get("kind")=="cog" and e.get("cog_guarded",false)==true
func draw_cog_guard(e:Dictionary,at:Vector2,extent:float)->void:
	var active:=cog_guard_visual(e)
	if active:
		var radius:=extent*.53
		for i in range(6):
			var angle:=TAU*float(i)/6.0
			draw_arc(at,radius,angle,angle+.57,5,Color("#f2c58c"),maxf(2.0,extent*.04),true)
	if OS.is_debug_build() and OS.has_feature("android") and cog_guard_state.get(int(e.id),null)!=active:
		cog_guard_state[int(e.id)]=active
		print("SS_NATIVE_PVP_COG_GUARD_DRAW ",int(active))
func draw_warden_status(e:Dictionary,at:Vector2,unit:float)->void:
	var visual:=warden_visual(e)
	if visual.get("status") in ["linked","muted","frozen"] and OS.is_debug_build() and OS.has_feature("android"):
		var key:="%d:%s"%[int(e.id),visual.status]
		if not ward_reported.has(key):
			ward_reported[key]=true;print("SS_NATIVE_PVP_WARDEN_DRAW ",visual.status)
	match str(visual.get("status","")):
		"linked":
			var radius:=unit*.46
			draw_circle(at,radius,Color(1.0,.73,.25,.12))
			draw_arc(at,radius,0,TAU,32,Color(1.0,.78,.34,.88),2.5,true)
			draw_arc(at,radius+unit*.07,0,TAU,32,Color(1.0,.9,.62,.4),1.5,true)
		"muted","frozen":
			var ice:bool=visual.status=="frozen"
			var tint:=Color("#8edfff") if ice else Color("#c6a7ef")
			var radius:=unit*.45
			for i in range(4):
				draw_arc(at,radius,float(i)*PI*.5,float(i)*PI*.5+PI*.30,12,Color(tint,.8),2,true)
			draw_line(at+Vector2(-unit*.23,unit*.23),at+Vector2(unit*.23,-unit*.23),Color(tint,.95),2.6,true)
func update_titan_shatters(snapshot:Dictionary)->void:
	var tick:=int(snapshot.get("tick",0))
	var next:Dictionary={}
	for e in snapshot.get("enemies",[]):
		if e.get("kind")!="titan":continue
		var id:=int(e.id);var shield:=float(e.shield)
		next[id]=shield
		if shield<=0.0 and float(titan_shield_memory.get(id,0.0))>0.0:
			# Visual-only cue from an actual observed authoritative shield
			# transition, never a local damage calculation or fake timer.
			if titan_shatters.size()>=4:titan_shatters.pop_front()
			titan_shatters.append({"id":id,"tick":tick,"at":Vector2(e.x,e.y)})
	titan_shield_memory=next
	titan_shatters=titan_shatters.filter(func(f):return tick-int(f.tick)<TITAN_SHATTER_TICKS)
func active_titan_arrivals()->Array:
	var result:Array=[]
	var tick:=int(state.get("tick",0))
	for entry in state.get("titan_arrivals",[]):
		if entry is Dictionary and tick-int(entry.tick)>=0 and tick-int(entry.tick)<SiegeRankedDuel.TITAN_ARRIVAL_TICKS:result.append(entry)
	return result
func draw_titan_arrivals(unit:float)->void:
	var tick:=int(state.get("tick",0))
	var arrivals:=active_titan_arrivals()
	for entry in arrivals:
		var age:=clampf(float(tick-int(entry.tick))/SiegeRankedDuel.TITAN_ARRIVAL_TICKS,0.0,1.0)
		var at:=point(Vector2(entry.x,entry.y))
		var radius:=unit*(.27+age*.90)
		draw_circle(at,radius,Color(1.0,.48,.16,(1.0-age)*.18))
		draw_arc(at,radius,0,TAU,40,Color(1.0,.75,.35,1.0-age),3.0,true)
		for i in range(8):
			var dir:=Vector2.from_angle(float(i)*TAU/8.0)
			draw_line(at+dir*radius*.72,at+dir*radius,Color(1.0,.90,.62,(1.0-age)*.9),2.0,true)
		if OS.is_debug_build() and OS.has_feature("android") and not arrival_reported.has(int(entry.id)):
			arrival_reported[int(entry.id)]=true;print("SS_NATIVE_PVP_TITAN_ARRIVAL_DRAW ",int(entry.lane)," ",int(entry.id))
	if not arrivals.is_empty():
		var latest=arrivals[-1]
		var text:="TITAN • GATE "+("A" if int(latest.lane)==0 else "B")
		var font:=ThemeDB.fallback_font
		var pixels:=maxi(14,roundi(unit*.25))
		var width:=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x+unit*.38
		var badge:=Rect2(Vector2((size.x-width)*.5,unit*.06),Vector2(width,unit*.48))
		draw_rect(badge,Color(.08,.045,.07,.88))
		draw_rect(badge,Color(.99,.65,.29,.9),false,1.5)
		draw_string(font,Vector2(badge.position.x+unit*.19,badge.position.y+unit*.33),text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,Color("#ffe1a0"))
func active_ritual_arrivals()->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	for entry in state.get("ritual_arrivals",[]):
		if not entry is Dictionary or entry.get("kind") not in ["chronarch","tempest"]:continue
		var remaining:=float(entry.get("time",0.0))
		var lane:=int(entry.get("lane",-1))
		if remaining<=0.0 or remaining>SiegeBattle.BOSS_ARRIVAL_TIME+.0001 or lane<0 or lane>=routes.size():continue
		rows.append(entry)
	return rows
func draw_ritual_arrivals(unit:float)->void:
	var arrivals:=active_ritual_arrivals()
	for entry in arrivals:
		var alpha:=clampf(float(entry.time)/SiegeBattle.BOSS_ARRIVAL_TIME,0.0,1.0)
		var at:=point(Vector2(entry.x,entry.y))
		var radius:=unit*(.35+(1.0-alpha)*.92)
		var tint:=Color("#8ffbf0") if entry.kind=="chronarch" else Color("#91dcff")
		var accent:=Color("#ffd191") if entry.kind=="chronarch" else Color("#b9a7ff")
		draw_circle(at,radius,Color(tint,alpha*.13))
		draw_arc(at,radius,0,TAU,36,Color(tint,alpha*.82),maxf(1.5,unit*.04),true)
		if cinematic_fx():
			draw_arc(at,radius*.78,(1.0-alpha)*TAU,(1.0-alpha)*TAU+PI*1.6,32,Color(accent,alpha*.86),2,true)
			for i in range(8):
				var direction:=Vector2.from_angle(TAU*float(i)/8.0+(1.0-alpha))
				draw_line(at+direction*radius*.92,at+direction*radius*1.16,Color(accent,alpha*.72),2.0,true)
		if OS.is_debug_build() and OS.has_feature("android") and not ritual_arrival_reported.has(int(entry.id)):
			ritual_arrival_reported[int(entry.id)]=true
			print("SS_NATIVE_PVP_RITUAL_ARRIVAL_DRAW ",entry.kind," ",int(entry.lane)," ",int(entry.id))
func draw_ritual_arrival_badge(unit:float)->void:
	var arrivals:=active_ritual_arrivals()
	if arrivals.is_empty():return
	var latest:=arrivals[-1]
	var caption:=("CHRONARCH" if latest.kind=="chronarch" else "TEMPEST KING")+" • GATE "+("A" if int(latest.lane)==0 else "B")
	var font:=ThemeDB.fallback_font
	var pixels:=maxi(14,roundi(unit*.25))
	var width:=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x+unit*.38
	var y:=unit*.06 if active_titan_arrivals().is_empty() else unit*.60
	var badge:=Rect2(Vector2((size.x-width)*.5,y),Vector2(width,unit*.48))
	var tint:=Color("#8ffbf0") if latest.kind=="chronarch" else Color("#b9a7ff")
	draw_rect(badge,Color(.08,.045,.07,.92))
	draw_rect(badge,tint,false,1.5)
	draw_string(font,Vector2(badge.position.x+unit*.19,badge.position.y+unit*.33),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,Color("#fff1d2"))
func titan_shield_fraction(e:Dictionary)->float:
	var shield:=float(e.get("shield",0.0))
	return clampf(shield/maxf(1.0,float(e.get("max_shield",shield))),0.0,1.0)
func draw_titan_shatters(unit:float)->void:
	var tick:=int(state.get("tick",0))
	for fx in titan_shatters:
		var age:=clampf(float(tick-int(fx.tick))/TITAN_SHATTER_TICKS,0.0,1.0)
		var at:=point(fx.at)
		if OS.is_debug_build() and OS.has_feature("android") and not titan_reported.has(int(fx.id)):
			titan_reported[int(fx.id)]=true;print("SS_NATIVE_PVP_TITAN_SHATTER_DRAW ",int(fx.id))
		var opacity:=1.0-age
		var radius:=unit*(.34+age*.75)
		draw_arc(at,radius,0,TAU,40,Color(.70,.88,1.0,opacity*.75),maxf(1.5,unit*.045),true)
		for i in range(8):
			var dir:=Vector2.from_angle(float(i)*TAU/8.0+.18)
			var outer:=at+dir*radius
			draw_line(outer-dir*unit*.15,outer,Color(.90,.96,1.0,opacity),maxf(1.0,unit*.045),true)
func tile_size()->Vector2:return size/Vector2(10,8)
func point(v:Vector2)->Vector2:return (v+Vector2(.5,.5))*tile_size()
func texture(name:String)->Texture2D:
	if not cached.has(name):cached[name]=load("res://assets/"+name+".webp")
	return cached[name]
func unit_art(kind:String,pose:int)->Texture2D:
	if kind=="hero":
		return texture("akira-swing-%d"%pose) if pose>=0 else texture("akira-painted")
	if PAINTED.has(kind):
		if pose>=0 and POSES.has(kind) and not (kind=="prism" and pose==0):
			return texture(str(POSES[kind])+"-%d"%pose)
		return texture(PAINTED[kind])
	var row:int=catalog.guardianRows.find(kind)
	if row<0:return null
	var key:="guardian_"+kind
	if not cached.has(key):
		var a:=AtlasTexture.new();a.atlas=GUARDIAN_ATLAS;a.region=Rect2(0,row*64,64,64);cached[key]=a
	return cached[key]
# Roster portraits crop only the existing original sprite alpha bounds,
# not the in-battle art, its animation frames or rendered combat scale.
func roster_portrait(kind:String)->Texture2D:
	var key:="roster_"+kind
	if cached.has(key):return cached[key]
	var source:=unit_art(kind,-1)
	if source==null:return null
	var bounds:Rect2
	var known:Array=ROSTER_CROPS.get(kind,[])
	if known.size()==2 and source.get_size()==Vector2.ONE*int(known[0]) and source.resource_path.ends_with(str(PAINTED.get(kind,""))+".webp"):
		bounds=known[1]
	else:
		# New art or a future alternate kit still uses its real alpha bounds.
		var img:=source.get_image()
		if img==null:return source
		if img.is_compressed() and img.decompress()!=OK:return source
		var used:=img.get_used_rect()
		if not used.has_area():return source
		bounds=Rect2(used.grow(5).intersection(Rect2i(Vector2i.ZERO,img.get_size())))
	var crop:=AtlasTexture.new()
	crop.atlas=source;crop.region=bounds
	crop.filter_clip=true
	cached[key]=crop
	return crop
func prewarm_titan_art()->void:
	# Only during a real forecast of Titan-bearing waves, not Home/lobby.
	for i in range(4):
		texture("obsidian-titan-walk-%d"%i)
		texture("obsidian-titan-fractured-%d"%i)
# A genuine upcoming boss forecast is the trigger. Load at most one
# original texture per idle frame instead of decoding all five on first attack.
func prewarm_ritual_art(kind:String)->void:
	if kind not in ["tempest","chronarch"] or not is_inside_tree():return
	var prefix:="tempest-king" if kind=="tempest" else "chronarch"
	var action:="tempest-king-action" if kind=="tempest" else "chronarch-ritual"
	var names:Array[String]=[prefix+"-painted"]
	for i in range(4):names.append(action+"-%d"%i)
	for name in names:
		if not is_inside_tree():return
		texture(name)
		await get_tree().process_frame
	ritual_family_ready[kind]=true
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PVP_BOSS_ART_PREWARM ",kind," ",names.size())
func prewarm_cog_art()->void:
	if not is_inside_tree():return
	texture("cog-revenant-painted")
	for i in range(4):
		await get_tree().process_frame
		if not is_inside_tree():return
		texture("cog-revenant-walk-%d"%i)
func prewarm_hourglass_art()->void:
	if not is_inside_tree():return
	texture("hourglass-sprite-painted")
	for i in range(4):
		await get_tree().process_frame
		if not is_inside_tree():return
		texture("hourglass-sprite-action-%d"%i)
func enemy_art(kind:String,progress:float,shield:float=0.0,action_pose:int=-1)->Texture2D:
	if kind=="tempest":return texture("tempest-king-action-%d"%action_pose) if action_pose>=0 and action_pose<4 else texture("tempest-king-painted")
	if kind=="chronarch":return texture("chronarch-ritual-%d"%action_pose) if action_pose>=0 and action_pose<4 else texture("chronarch-painted")
	if kind=="cog":return texture("cog-revenant-walk-%d"%posmod(floori(progress*4.0),4))
	if kind=="hourglass":return texture("hourglass-sprite-action-%d"%action_pose) if action_pose in [0,1,2,3] else texture("hourglass-sprite-painted")
	if ENEMY_POSES.has(kind):
		var family:String=ENEMY_POSES[kind]
		if kind=="shield" and shield<=0.0:family="sentinel-unwarded"
		if kind=="titan" and shield<=0.0:family="obsidian-titan-fractured"
		return texture("%s-%d"%[family,posmod(floori(progress*8.0),4)])
	var row:int=catalog.enemyRows.find(kind)
	if row<0:return null
	var key:="enemy_"+kind
	if not cached.has(key):
		var a:=AtlasTexture.new();a.atlas=ENEMY_ATLAS;a.region=Rect2(0,row*64,64,64);cached[key]=a
	return cached[key]
func enemy_extent(kind:String,unit:float)->float:
	if kind in ["tempest","chronarch"]:return unit*1.62
	if kind=="titan":return unit*1.50
	if kind=="hound":return unit*1.26
	if kind=="cog":return unit*1.20
	if kind=="hourglass":return unit*1.30
	return unit*1.05 if ENEMY_POSES.has(kind) else unit*.88
func guardian_extent(kind:String,unit:float)->float:
	# The aligned HD Scribe preserves its former visible body height despite
	# safe transparent casting margins, without changing any gameplay cell.
	if kind=="prism":return unit*1.40
	return unit*1.25 if PAINTED.has(kind) else unit*.99
func hero_extent(unit:float,moving:bool=false)->float:
	return unit*(1.56 if moving else 1.48)
func actor_rect(at:Vector2,extent:float)->Rect2:
	# Stable atlas canvas across all poses; larger silhouettes without
	# cropping animation frames or shifting their true gameplay anchor.
	return Rect2(at-Vector2(extent*.5,extent*.65),Vector2.ONE*extent)
func enemy_bar_rect(at:Vector2,extent:float,unit:float)->Rect2:
	# Keep the health bar above the scaled character, within the field.
	return Rect2(Vector2(at.x-unit*.28,maxf(1.0,at.y-extent*.48)),Vector2(unit*.56,maxf(3.0,unit*.055)))
func enemy_facing(enemy:Dictionary)->float:
	if routes.is_empty():return 1.0
	var lane:=clampi(int(enemy.get("lane",0)),0,routes.size()-1)
	var route:Array=routes[lane]
	if route.size()<2:return 1.0
	var index:=clampi(floori(float(enemy.progress)),0,route.size()-2)
	# Vertical turns retain the last horizontal direction instead of flickering.
	for i in range(index,-1,-1):
		var dx:float=route[i+1].x-route[i].x
		if absf(dx)>.01:return signf(dx)
	return 1.0
func draw_actor(art:Texture2D,at:Vector2,extent:float)->void:
	if art:draw_texture_rect(art,actor_rect(at,extent),false)
func guardian_cue_visual(t:Dictionary)->Dictionary:
	var cue=t.get("cue",[])
	if not cue is Array or cue.size()!=2 or cue[0] not in ["deploy","upgrade"] or not (cue[1] is float or cue[1] is int):return {}
	var remaining:=float(cue[1])
	if not is_finite(remaining) or remaining<=0.0 or remaining>SiegeBattle.GUARDIAN_CUE_TIME+.001:return {}
	return {"kind":str(cue[0]),"alpha":clampf(remaining/SiegeBattle.GUARDIAN_CUE_TIME,0.0,1.0)}
func guardian_cue_offset(t:Dictionary,unit:float)->Vector2:
	var cue:=guardian_cue_visual(t)
	return Vector2(0,-unit*.14*float(cue.alpha)) if cue.get("kind")=="deploy" else Vector2.ZERO
func draw_ranked_guardian_cue(t:Dictionary,at:Vector2,unit:float)->void:
	var cue:=guardian_cue_visual(t)
	if cue.is_empty():return
	var alpha:=float(cue.alpha);var age:=1.0-alpha
	var ink:=Color("#ffe09b") if cue.kind=="upgrade" else Color(str(catalog.towers[t.kind].color)).lightened(.44)
	var base:=at+Vector2(0,unit*.25)
	var radius:=unit*(.25+age*.50)
	draw_arc(base,radius,0,TAU,28,Color(ink,alpha*.9),2.6,true)
	if cinematic_fx():draw_arc(base,radius*.65,0,TAU,24,Color(ink,alpha*.42),unit*.06,true)
	if cue.kind=="upgrade":
		for i in range(3):
			var pos:=base+Vector2((i-1)*unit*.17,-unit*(.28+age*.50))
			draw_line(pos+Vector2(-unit*.08,unit*.08),pos,Color(ink,alpha),2.2,true)
			draw_line(pos,pos+Vector2(unit*.08,unit*.08),Color(ink,alpha),2.2,true)
	if not guardian_cue_reported.has(cue.kind) and OS.is_debug_build() and OS.has_feature("android"):
		guardian_cue_reported[cue.kind]=true
		print("SS_NATIVE_PVP_GUARDIAN_CUE_DRAW ",cue.kind," ",str(t.kind)," ",int(t.level))
func begin_final_defeat_presentation()->bool:
	if state.get("phase") not in ["won","lost"] or not state.get("finished",false):return false
	final_visual_rows.clear();final_shrine_rows.clear()
	for row in state.get("defeats",[]):
		if not defeat_visual(row).is_empty():final_visual_rows.append(row.duplicate(true))
	for fx in state.get("effects",[]):
		if not shrine_impact_info(fx,minf(tile_size().x,tile_size().y)).is_empty():final_shrine_rows.append(fx.duplicate(true))
	final_visual_active=not final_visual_rows.is_empty() or not final_shrine_rows.is_empty()
	final_visual_reported=false
	queue_redraw()
	return final_visual_active
func _process(dt:float)->void:
	advance_visible_relocation(dt)
	if not final_visual_active or (final_visual_rows.is_empty() and final_shrine_rows.is_empty()):return
	# Presentation copy only; authoritative score/state remains untouched.
	for i in range(final_visual_rows.size()-1,-1,-1):
		final_visual_rows[i][6]=maxf(0.0,float(final_visual_rows[i][6])-dt)
		if final_visual_rows[i][6]<=0.0:final_visual_rows.remove_at(i)
	for i in range(final_shrine_rows.size()-1,-1,-1):
		final_shrine_rows[i].time=maxf(0.0,float(final_shrine_rows[i].time)-dt)
		if final_shrine_rows[i].time<=0.0:final_shrine_rows.remove_at(i)
	queue_redraw()
func visible_defeats()->Array:
	return final_visual_rows if final_visual_active else state.get("defeats",[])
func visible_attack_effects()->Array:
	return final_shrine_rows if final_visual_active else state.get("effects",[])
func defeat_visual(row:Variant)->Dictionary:
	if not row is Array or row.size()!=10 or not catalog.get("enemies",{}).has(str(row[0])):return {}
	var left:=float(row[6]);var duration:=float(row[7])
	if not is_finite(left) or not is_finite(duration) or left<=0 or duration<=0 or left>duration+.001 or duration>SiegeBattle.BOSS_DEFEAT_FX_TIME+.001:return {}
	var kind:=str(row[0])
	var boss:=bool(row[8])
	if boss!=(kind in SiegeBattle.BOSS_TYPES):return {}
	return {"kind":kind,"id":int(row[1]),"x":float(row[2]),"y":float(row[3]),"progress":float(row[4]),"lane":int(row[5]),"alpha":clampf(left/duration,0.0,1.0),"boss":boss,"shield":float(row[9])}
func draw_ranked_defeat(row:Variant,unit:float)->void:
	var g:=defeat_visual(row)
	if g.is_empty():return
	var at:=point(Vector2(g.x,g.y))
	var alpha:=float(g.alpha);var age:=1.0-alpha
	var art:=enemy_art(g.kind,float(g.progress),float(g.shield))
	var extent:=enemy_extent(g.kind,unit)*(.72+.28*alpha)
	var pos:=at+Vector2(0,-unit*.22*age)
	var hue:=Color("#ffe2a0") if g.boss else Color(str(catalog.enemies[g.kind].color)).lightened(.28)
	if art!=null:
		draw_set_transform(pos,0,Vector2(enemy_facing(g),1))
		draw_texture_rect(art,actor_rect(Vector2.ZERO,extent),false,Color(1,1,1,alpha*.56))
		draw_set_transform(Vector2.ZERO)
	var radius:=unit*(.18+age*.60)*(1.7 if g.boss else 1.0)
	if g.boss:
		draw_circle(at,radius,Color(hue,alpha*.14))
		draw_arc(at,radius,0,TAU,36,Color(hue,alpha*.86),3,true)
		if cinematic_fx():draw_arc(at,radius*.64,0,TAU,24,Color(hue,alpha*.5),2,true)
	var motes:=defeat_mote_count(g.boss)
	for i in range(motes):
		var phi:=TAU*float(i)/float(motes)+float(int(g.id)%5)*.31
		var mote:=at+Vector2(cos(phi),sin(phi))*radius+Vector2(0,-unit*age*.28)
		draw_circle(mote,maxf(1.0,unit*.052*alpha),Color(hue,alpha*.8))
	if not defeat_reported.has(g.kind) and OS.is_debug_build() and OS.has_feature("android"):
		defeat_reported[g.kind]=true;print("SS_NATIVE_PVP_DEFEAT_DRAW ",str(g.kind)," ",int(g.boss))
func actor_facing(actor:Dictionary)->int:
	return -1 if int(actor.get("pose",-1))>=0 and actor.get("face")==-1 else 1
func draw_actor_facing(art:Texture2D,at:Vector2,extent:float,actor:Dictionary,kind:String)->void:
	if actor_facing(actor)<0:
		draw_set_transform(at,0,Vector2(-1,1))
		draw_actor(art,Vector2.ZERO,extent)
		draw_set_transform(Vector2.ZERO)
		if art!=null and not facing_reported.has(kind) and OS.is_debug_build() and OS.has_feature("android"):
			facing_reported[kind]=true;print("SS_NATIVE_PVP_LEFT_ATTACK_DRAW ",kind)
	else:draw_actor(art,at,extent)
func projectile_art(kind:String)->Texture2D:
	return PROJECTILE_ART.get(kind,PROJECTILE_ART.spirit)
func projectile_direction(p:Dictionary)->Vector2:
	var motion:=point(Vector2(p.x,p.y))-point(Vector2(p.px,p.py))
	if motion.length_squared()>.0001:return motion.normalized()
	var fallback:=point(Vector2(p.get("tx",p.x),p.get("ty",p.y)))-point(Vector2(p.get("ox",p.px),p.get("oy",p.py)))
	return fallback.normalized() if fallback.length_squared()>.0001 else Vector2.RIGHT
func draw_ranked_projectile(p:Dictionary,unit:float)->void:
	var tip:=point(Vector2(p.x,p.y))
	var previous:=point(Vector2(p.px,p.py))
	var shot:=str(p.kind)
	var art:=projectile_art(shot)
	var length:=unit*(.96 if shot=="flame" else .87 if shot=="frost" else .78)
	var height:=length*float(art.get_height())/float(art.get_width())
	var direction:=projectile_direction(p)
	var ink:=Color("#9de9ff") if shot=="frost" else Color("#ffa15c") if shot=="flame" else Color("#ffdea9")
	draw_line(previous,tip,Color(ink,.58),maxf(1.0,unit*.05),true)
	draw_set_transform(tip,direction.angle())
	draw_texture_rect(art,Rect2(Vector2(-length*.91,-height*.5),Vector2(length,height)),false)
	draw_set_transform(Vector2.ZERO)
	if online_observer and OS.is_debug_build() and OS.has_feature("android") and online_projectile_draw_seat!=int(state.get("seat",-1)):
		online_projectile_draw_seat=int(state.seat)
		print("SS_NATIVE_ONLINE_WATCH_DRAW ",online_projectile_draw_seat," ",shot)
func ranked_spell_art(fx:Dictionary)->Texture2D:
	if fx.get("kind","")!="skill" or fx.get("hero_spell","")!="akira":return null
	return texture("dragon-spirit-vfx")
func effect_alpha(fx:Dictionary)->float:
	return clampf(float(fx.time)/maxf(.01,float(fx.duration)),0.0,1.0)
func draw_ranked_spell(fx:Dictionary,unit:float)->void:
	var art:=ranked_spell_art(fx)
	if not art:return
	var life:=effect_alpha(fx)
	var radius:=float(fx.radius)*unit
	var origin:=point(Vector2(fx.tx,fx.ty))
	var travel:=1.0-life
	var extent:=radius*(1.20+.88*travel)
	draw_set_transform(origin,travel*1.1)
	draw_texture_rect(DRAGON_RING_ART,Rect2(-Vector2.ONE*radius*1.10,Vector2.ONE*radius*2.20),false,Color(1,1,1,life*.82))
	draw_texture_rect(art,Rect2(-Vector2.ONE*extent*.5,Vector2.ONE*extent),false,Color(1,1,1,minf(1.0,life*1.25)))
	draw_set_transform(Vector2.ZERO)
	if life>.3:
		var flare:=clampf((life-.3)/.7,0.0,1.0)
		var contacts:Array=fx.get("contacts",[])
		for i in range(mini(spell_contact_budget(),contacts.size())):
			var hit:=point(Vector2(contacts[i][0],contacts[i][1]))
			var r:=unit*(.11+travel*.26)
			draw_circle(hit,r,Color(1,.48,.18,.30*flare))
			draw_arc(hit,r,0,TAU,20,Color(1,.83,.47,flare),2,true)
func draw_ranked_sword(fx:Dictionary,unit:float)->void:
	var a:=point(Vector2(fx.x,fx.y));var z:=point(Vector2(fx.tx,fx.ty))
	var direction:=(z-a).normalized()
	if direction==Vector2.ZERO:direction=Vector2.RIGHT
	var life:=effect_alpha(fx)
	var extent:=maxf(unit*1.25,minf(a.distance_to(z)*1.5,unit*2.8))*(1.0+(1.0-life)*.15)
	var anchor:=z-direction*extent*.20
	draw_set_transform(anchor,direction.angle()+PI*.75)
	draw_texture_rect(texture("sword-slash-hd"),Rect2(-Vector2.ONE*extent*.5,Vector2.ONE*extent),false,Color(1,1,1,life))
	draw_set_transform(Vector2.ZERO)
	draw_circle(z,unit*(.07+.08*(1.0-life)),Color(1,.73,.38,life*.65))
# Shrine status is a visual readout of the authoritative shared life
# pool, never a modification of the cached terrain or a guessed damage event.
func enemy_near_shrine(enemy:Dictionary)->bool:
	var raw_lane:Variant=enemy.get("lane");var value:Variant=enemy.get("progress")
	if not (raw_lane is int or raw_lane is float) or not is_finite(float(raw_lane)) or float(raw_lane)!=floorf(float(raw_lane)):return false
	var lane:=int(raw_lane)
	if lane<0 or lane>=routes.size() or not (value is int or value is float) or not is_finite(float(value)):return false
	var route:Array=routes[lane]
	return route.size()>1 and float(value)>=float(route.size()-1)-SHRINE_ALERT_STEPS
func refresh_shrine_approach_cache()->void:
	# One authoritative state projection. Zoom/minimap and field draws share
	# it instead of scanning the entire enemy list for each redraw.
	shrine_approach_cache.clear();shrine_near_enemy_cache.clear();shrine_approach_rebuilds+=1
	for enemy in state.get("enemies",[]):
		if not enemy is Dictionary or not enemy_near_shrine(enemy):continue
		var end:=Vector2(routes[int(enemy.lane)][-1])
		shrine_approach_cache[end]=int(shrine_approach_cache.get(end,0))+1
		var id:Variant=enemy.get("id")
		if (id is int or id is float) and is_finite(float(id)) and float(id)==floorf(float(id)) and int(id)>=0:shrine_near_enemy_cache[int(id)]=true
func current_enemy_near_shrine(enemy:Dictionary)->bool:
	var id:Variant=enemy.get("id")
	return (id is int or id is float) and is_finite(float(id)) and float(id)==floorf(float(id)) and shrine_near_enemy_cache.has(int(id))
func shrine_approach_cells()->Dictionary:
	return shrine_approach_cache.duplicate()
func shrine_health_rows()->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	var raw=state.get("lives")
	if not (raw is int or raw is float):return result
	if not is_finite(float(raw)) or float(raw)!=floorf(float(raw)) or int(raw)<0 or int(raw)>10:return result
	var lives:=int(raw)
	var tint:=Color("#9de9e8") if lives>6 else (Color("#ffd191") if lives>3 else Color("#ff846e"))
	var seen:Dictionary={}
	var approach:=shrine_approach_cache
	for route in routes:
		if route.is_empty():continue
		var cell:=Vector2i(route[-1])
		if seen.has(cell):continue
		seen[cell]=true
		result.append({"cell":cell,"lives":lives,"tint":tint,"critical":lives<=3,"incoming":int(approach.get(Vector2(cell),0))})
	return result
func draw_ranked_shrine_status(unit:float)->void:
	var incoming_total:=0
	for row in shrine_health_rows():
		var at:=point(Vector2(row.cell))
		var lives:=int(row.lives);var tint:Color=row.tint
		var radius:=unit*.43
		draw_arc(at,radius,0,TAU,40,Color("#151322"),maxf(3.0,unit*.07),true)
		for i in range(10):
			var start:=-PI*.5+TAU*float(i)/10.0+.055
			var end:=-PI*.5+TAU*float(i+1)/10.0-.055
			draw_arc(at,radius,start,end,5,Color(tint,.96) if i<lives else Color("#3d283c"),maxf(1.6,unit*.035),true)
		if row.critical and lives>0 and cinematic_fx():
			var pulse:=.42+.23*sin(float(state.get("tick",0))*.18)
			draw_arc(at,radius*1.12,0,TAU,32,Color(tint,pulse),1.5,true)
		var incoming:=int(row.incoming)
		if incoming>0 and lives>0:
			incoming_total+=incoming
			# The true last-two-route-step approach is different from damage:
			# add a warm outward rim without changing the health segment tint.
			var alert_radius:=unit*.59
			var pulse:=.68+.24*sin(float(state.get("tick",0))*.18) if cinematic_fx() else .84
			draw_arc(at,alert_radius,0,TAU,32,Color(1.0,.28,.16,pulse),maxf(2.0,unit*.065),true)
			var font:=ThemeDB.fallback_font;var pixels:=maxi(12,roundi(unit*.20))
			var caption:="! %d"%incoming
			var width:=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
			var badge:=Vector2(clampf(at.x-width*.5-6,3.0,maxf(3.0,size.x-width-15)),clampf(at.y-alert_radius-pixels-8,3.0,maxf(3.0,size.y-pixels-11)))
			draw_rect(Rect2(badge,Vector2(width+12,pixels+7)),Color(.14,.06,.10,.94))
			draw_rect(Rect2(badge,Vector2(width+12,pixels+7)),Color("#ff9270"),false,1.2)
			draw_string(font,badge+Vector2(6,pixels),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,Color("#ffcf9f"))
		if OS.is_debug_build() and OS.has_feature("android") and not shrine_health_reported.has(lives):
			shrine_health_reported[lives]=true;print("SS_NATIVE_PVP_SHRINE_RING ",lives," ",int(row.critical))
	if OS.is_debug_build() and OS.has_feature("android") and incoming_total!=reported_shrine_approach:
		reported_shrine_approach=incoming_total;print("SS_NATIVE_PVP_SHRINE_APPROACH_DRAW ",incoming_total)
func shrine_impact_info(fx:Dictionary,unit:float)->Dictionary:
	if fx.get("kind")!="shrine_hit" or not (fx.get("loss") is int or fx.get("loss") is float):return {}
	var loss:=float(fx.loss)
	if not is_finite(loss) or loss<=0.0 or loss!=floorf(loss):return {}
	var alpha:=effect_alpha(fx)
	if alpha<=0.0:return {}
	var at:=point(Vector2(fx.tx,fx.ty))
	var text:="−%d SHRINE"%int(loss)
	var font:=ThemeDB.fallback_font
	var font_size:=maxi(12,roundi(unit*.22))
	var width:=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	var pos:=Vector2(clampf(at.x-width*.5,4.0,maxf(4.0,size.x-width-4.0)),clampf(at.y-unit*(.45+(1.0-alpha)*.38),float(font_size+4),maxf(float(font_size+4),size.y-4.0)))
	return {"alpha":alpha,"at":at,"text":text,"font_size":font_size,"text_position":pos,"width":width}
func draw_ranked_shrine_impact(fx:Dictionary,unit:float)->bool:
	var info:=shrine_impact_info(fx,unit)
	if info.is_empty():return false
	var alpha:=float(info.alpha);var at:Vector2=info.at
	var r:=unit*(.34+(1.0-alpha)*.78)
	if cinematic_fx():draw_circle(at,r,Color("#ff846e",alpha*.15))
	draw_arc(at,r,0,TAU,28,Color("#ff846e",alpha*.9),3,true)
	var size_px:=int(info.font_size);var pos:Vector2=info.text_position
	draw_string_outline(ThemeDB.fallback_font,pos,str(info.text),HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,4,Color(0,0,0,alpha*.88))
	draw_string(ThemeDB.fallback_font,pos,str(info.text),HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,Color("#ffd0bd",alpha))
	if not shrine_impact_reported and OS.is_debug_build() and OS.has_feature("android"):
		shrine_impact_reported=true;print("SS_NATIVE_PVP_SHRINE_IMPACT_DRAW ",int(fx.loss))
	return true
func guardian_effect_art(fx:Dictionary)->Texture2D:
	match str(fx.get("kind","")):
		"glacier_strike":return texture("glacier-slash-vfx")
		"tide_pulse":
			if float(fx.get("radius",0.0))>0.0:return texture("tide-pulse-painted")
	return null
func guardian_effect_points(fx:Dictionary)->Array[Vector2]:
	return [point(Vector2(fx.x,fx.y)),point(Vector2(fx.tx,fx.ty))]
func draw_ranked_guardian_fx(fx:Dictionary,unit:float)->bool:
	var kind:=str(fx.get("kind",""))
	if kind not in ["glacier_strike","tide_pulse","prism_beam","thunder_cast","thunder_jump"]:return false
	var points:=guardian_effect_points(fx);var a:=points[0];var z:=points[1]
	var life:=effect_alpha(fx);var d:Vector2=(z-a).normalized()
	if d==Vector2.ZERO:d=Vector2.RIGHT
	match kind:
		"glacier_strike":
			var art:=guardian_effect_art(fx)
			if art==null:return false
			var extent:=maxf(unit*1.25,minf(a.distance_to(z)*1.5,unit*2.8))*(1.0+(1.0-life)*.15)
			draw_set_transform(z-d*extent*.20,d.angle()+PI*.75)
			draw_texture_rect(art,Rect2(-Vector2.ONE*extent*.5,Vector2.ONE*extent),false,Color(1,1,1,life))
			draw_set_transform(Vector2.ZERO)
			draw_circle(z,unit*(.06+.08*(1-life)),Color("#bcefff",life*.56))
		"tide_pulse":
			var art:=guardian_effect_art(fx)
			if art==null:return false
			var start:=a+d*unit*.40
			draw_line(start,z,Color(.29,.75,.97,life*.28),unit*.20,true)
			draw_line(start,z,Color(.69,.96,1.0,life),2.3,true)
			var radius:=float(fx.radius)
			var extent:=tile_size()*radius*2.0*(.20+.80*(1.0-life))
			draw_texture_rect(art,Rect2(z-extent*.5,extent),false,Color(1,1,1,life*.76))
			draw_set_transform(z,0,tile_size())
			draw_arc(Vector2.ZERO,radius,0,TAU,36,Color(.49,.88,1.0,life*.32),.025,true)
			draw_set_transform(Vector2.ZERO)
		"prism_beam":
			var start:=a+d*unit*.40
			if cinematic_fx():draw_line(start,z,Color(.25,.88,.78,life*.33),unit*.32,true)
			draw_line(start,z,Color("#8af6dc",life),maxf(3.0,unit*.11),true)
			draw_line(start,z,Color(1,1,1,life),2.2,true)
			draw_circle(z,unit*(.12+.22*(1.0-life)),Color("#d5ffed",life*.7))
		"thunder_cast","thunder_jump":
			var v:=z-a;var side:=d.orthogonal()*unit*(.11+.08*life)
			var bolt:=PackedVector2Array([a,a+v*.23+side,a+v*.42-side,a+v*.66+side*.72,a+v*.82-side*.5,z])
			if cinematic_fx():draw_polyline(bolt,Color(1,.65,.17,life*.35),unit*.22,true)
			draw_polyline(bolt,Color(1,.87,.34,life),maxf(2.8,unit*.07),true)
			draw_polyline(bolt,Color(1,.99,.82,life),1.7,true)
			draw_circle(z,unit*.06+2.0*life,Color(1,.95,.54,life))
	if not guardian_fx_reported.has(kind) and OS.is_debug_build() and OS.has_feature("android"):
		guardian_fx_reported[kind]=true;print("SS_NATIVE_PVP_GUARDIAN_FX_DRAW ",kind)
	return true
func move_art(hero:Dictionary)->Texture2D:
	var movement:Dictionary=hero.get("movement",{})
	if movement.is_empty() or int(hero.get("pose",-1))>=0:return null
	var pose:=clampi(int(movement.get("pose",0)),0,3)
	return texture("akira-relocate-%d"%pose)
func hero_skill_fraction()->float:
	if state.get("phase")!="wave":return -1.0
	var hero:Dictionary=state.get("hero",{})
	if not hero.has("skill_cd"):return -1.0
	var cooldown:=float(catalog.heroes.akira.cooldown)
	if cooldown<=0.0:return -1.0
	return 1.0-clampf(float(hero.skill_cd)/cooldown,0.0,1.0)
func draw_hero_skill_ring(at:Vector2,unit:float)->void:
	var fraction:=hero_skill_fraction()
	if fraction<0.0:return
	# Measured from the authoritative, fixed Akira cooldown. UI does not
	# advance time, predict availability, or alter the server's cast rules.
	var ready:=fraction>=1.0
	var base:=at+Vector2(0,unit*.20)
	var radius:=unit*.37
	draw_arc(base,radius,0,TAU,28,Color(.10,.08,.14,.83),maxf(2.5,unit*.055),true)
	if fraction>0.0:draw_arc(base,radius,-PI*.5,-PI*.5+TAU*fraction,28,Color("#ffdc85") if ready else Color("#7acbe9"),maxf(1.6,unit*.035),true)
	if ready:draw_arc(base,radius+2.3,0,TAU,28,Color(1.0,.74,.32,.28),1.5,true)
	var phase:="ready" if ready else "recovering"
	if OS.is_debug_build() and OS.has_feature("android") and phase!=reported_skill_ring:
		reported_skill_ring=phase;print("SS_NATIVE_PVP_HERO_SKILL_RING ",phase)
## A single validated, newest allied signal drives both the field and banner.
static func active_team_ping(s:Dictionary)->Dictionary:
	if s.get("ping_supported",false)!=true or s.get("finished",false):return {}
	var chosen:Dictionary={}
	var count:=int(s.get("team_size",0));var side:=int(s.get("team",-1));var now:=int(s.get("tick",0))
	if count not in [2,4] or side not in [0,1]:return {}
	var raw:Variant=s.get("team_pings",[])
	if not raw is Array:return {}
	for row in raw:
		if not row is Dictionary:continue
		var seat:=int(row.get("seat",-1));var event_tick:=int(row.get("tick",-1));var kind:=str(row.get("kind",""))
		if seat<side*count or seat>=(side+1)*count or event_tick<0 or event_tick>now or now-event_tick>=90 or kind not in TEAM_PING_KINDS:continue
		if chosen.is_empty() or event_tick>=int(chosen.tick):chosen=row
	return chosen
func gate_callout()->Dictionary:
	var row:=active_team_ping(state)
	var lane:int={"gate_a":0,"gate_b":1}.get(row.get("kind",""),-1)
	if lane<0 or lane>=routes.size() or routes[lane].is_empty():return {}
	return {"lane":lane,"cell":Vector2(routes[lane][0]),"age":clampf(float(int(state.tick)-int(row.tick))/90.0,0.0,1.0),"seat":int(row.seat),"tick":int(row.tick)}
func draw_team_gate_callout(unit:float)->void:
	var cue:=gate_callout()
	var marker:="" if cue.is_empty() else "%d %d"%[cue.lane,cue.tick]
	if OS.is_debug_build() and OS.has_feature("android") and marker!=reported_gate_callout:
		reported_gate_callout=marker
		if not cue.is_empty():print("SS_NATIVE_PVP_TEAM_GATE_DRAW ",cue.lane," ",int(cue.cell.x)," ",int(cue.cell.y)," ",cue.seat)
		else:print("SS_NATIVE_PVP_TEAM_GATE_CLEAR")
	if cue.is_empty():return
	var at:=point(cue.cell)
	var alpha:=1.0-float(cue.age)*.56
	# Distinct cool communication cue, not the warm enemy-spawn effect.
	var radius:=unit*.39
	draw_arc(at,radius,0,TAU,28,Color(.04,.13,.20,alpha*.90),maxf(3.0,unit*.09),true)
	draw_arc(at,radius,0,TAU,28,Color(.35,.96,1.0,alpha),maxf(2.0,unit*.052),true)
	var outer:=radius+unit*.10
	for i in range(4):
		var direction:=Vector2.from_angle(float(i)*PI*.5+PI*.25)
		var tip:=at+direction*outer
		draw_line(tip-direction*unit*.07+direction.orthogonal()*unit*.06,tip,Color(.72,1.0,1.0,alpha),2.2,true)
		draw_line(tip,tip-direction*unit*.07-direction.orthogonal()*unit*.06,Color(.72,1.0,1.0,alpha),2.2,true)
func draw_hero_snapshot(hero:Dictionary,unit:float)->void:
	var use_retained:=not visible_relocation.is_empty() and int(hero.get("pose",-1))<0
	hero=projected_hero_movement(hero)
	var at:=point(Vector2(hero.x,hero.y))
	draw_hero_skill_ring(at,unit)
	var movement:Dictionary=hero.get("movement",{})
	var motion_art:=move_art(hero)
	if not movement.is_empty():
		var origin:=point(Vector2(movement.origin[0],movement.origin[1]))
		var alpha:=clampf(float(movement.time)/maxf(.01,float(movement.duration)),0,1)
		var age:=1.0-alpha
		draw_arc(origin,unit*(.18+age*.30),0,TAU,32,Color(1,.67,.30,alpha*.40),2,true)
		draw_arc(at,unit*(.23+age*.34),0,TAU,32,Color(1,.78,.38,alpha*.8),2.4,true)
		var route:Array=movement.get("route",[])
		if route.size()>=2:
			var progress:=age*float(route.size()-1)
			var segment:=mini(floori(progress),route.size()-2)
			var a:=point(Vector2(route[segment][0],route[segment][1]))
			var z:=point(Vector2(route[segment+1][0],route[segment+1][1]))
			var echo:=a.lerp(z,progress-float(segment))
			draw_line(a,echo,Color(1,.68,.30,alpha*.42),unit*.11,true)
			if motion_art and cinematic_fx():
				draw_set_transform(echo,0,Vector2(-1 if z.x<a.x else 1,1))
				draw_texture_rect(motion_art,actor_rect(Vector2.ZERO,hero_extent(unit,true)),false,Color(1,1,1,alpha*.28))
				draw_set_transform(Vector2.ZERO)
		if motion_art:
			draw_set_transform(at,0,Vector2(-1 if movement.target[0]<movement.origin[0] else 1,1))
			draw_actor(motion_art,Vector2.ZERO,hero_extent(unit,true))
			if use_retained:relocation_drawn=true
			draw_set_transform(Vector2.ZERO)
			if OS.is_debug_build() and OS.has_feature("android"):
				var marker:="%d:%d:%d"%[int(hero.x),int(hero.y),int(movement.pose)]
				if not move_reported.has(marker):
					move_reported[marker]=true
					print("SS_NATIVE_PVP_HERO_MOVE_DRAW ",int(hero.x)," ",int(hero.y)," ",int(movement.pose))
			return
	draw_actor_facing(unit_art("hero",int(hero.get("pose",-1))),at,hero_extent(unit),hero,"hero")
func selected_range()->float:
	for t in state.get("towers",[]):
		if Vector2i(int(t.x),int(t.y))==selected:return clampf(float(t.get("range",0.0)),0.0,10.0)
	return 0.0
func selected_upgrade_range()->float:
	if state.get("phase")!="build":return 0.0
	for t in state.get("towers",[]):
		if Vector2i(int(t.x),int(t.y))!=selected:continue
		var cost:=int(t.get("upgrade_cost",-1))
		if cost<0 or int(state.get("gold",0))<cost:return 0.0
		var preview=t.get("upgrade_preview",[])
		if not preview is Array or preview.size()!=3:return 0.0
		if not (preview[0] is int or preview[0] is float) or not is_finite(float(preview[0])):return 0.0
		var reach:=float(preview[0])
		return reach if reach>selected_range() and reach<=10.0 else 0.0
	return 0.0
# Exact legal-pad geometry is unchanged while only HP, spell timers,
# gold within the same affordability band, and unit positions change.
# Cache the candidate list itself, not only its existing draw commands.
func build_hint_state_key()->Array:
	if build_hint_kind not in SiegeRankedDuel.KIT or not catalog.has("towers") or not is_instance_valid(terrain):return ["off"]
	if state.get("phase") not in ["build","wave"] or int(state.get("gold",0))<int(catalog.towers[build_hint_kind].cost):return ["off"]
	var towers:Array=state.get("towers",[])
	if towers.size()>=SiegeRankedDuel.GUARDIAN_CAPACITY:return ["off"]
	var cells:Array[Vector2i]=[]
	for t in towers:
		var cell:=Vector2i(int(t.x),int(t.y))
		if cell==selected:return ["off"]
		cells.append(cell)
	return [build_hint_kind,cells]
func refresh_cached_build_pads()->void:
	var key:=build_hint_state_key()
	if key==build_candidate_key:return
	build_candidate_key=key
	build_candidate_recompute_count+=1
	build_pads=available_build_pads()
	if is_instance_valid(build_overlay):build_overlay.update_cells(build_pads)
func available_build_pads()->Array[Vector2i]:
	var pads:Array[Vector2i]=[]
	if build_hint_kind not in SiegeRankedDuel.KIT or not catalog.has("towers") or not is_instance_valid(terrain):return pads
	if state.get("phase") not in ["build","wave"] or int(state.get("gold",0))<int(catalog.towers[build_hint_kind].cost):return pads
	var towers:Array=state.get("towers",[])
	if towers.size()>=SiegeRankedDuel.GUARDIAN_CAPACITY:return pads
	var occupied:Dictionary={}
	for t in towers:
		var cell:=Vector2i(int(t.x),int(t.y))
		if cell==selected:return pads # Inspect an existing guardian without hint clutter.
		occupied[cell]=true
	for y in range(8):
		for x in range(10):
			var cell:=Vector2i(x,y)
			if not blocked.has(cell) and not terrain.road_coverage.has(cell) and not occupied.has(cell):pads.append(cell)
	return pads
func draw_selected_range()->void:
	var radius:=selected_range()
	if radius<=0.0:return
	# Board coordinates are square in gameplay, but physical tiles may be
	# rectangular on mobile: transform the actual rule radius per axis.
	draw_set_transform(point(Vector2(selected)),0, tile_size())
	draw_circle(Vector2.ZERO,radius,Color(.96,.76,.30,.075))
	draw_arc(Vector2.ZERO,radius,0,TAU,64,Color(.98,.80,.42,.7),.026,true)
	var upgraded:=selected_upgrade_range()
	if upgraded>radius:
		for i in range(8):
			var start:=TAU*float(i)/8.0
			draw_arc(Vector2.ZERO,upgraded,start,start+TAU*.088,8,Color(.52,.98,.88,.72),.022,true)
		if OS.is_debug_build() and OS.has_feature("android"):
			var key:="%d:%d:%.2f"%[selected.x,selected.y,upgraded]
			if not upgrade_range_reported.has(key):
				upgrade_range_reported[key]=true;print("SS_NATIVE_PVP_UPGRADE_PREVIEW_DRAW ",selected.x," ",selected.y," ",upgraded)
	draw_set_transform(Vector2.ZERO)
	if OS.is_debug_build() and OS.has_feature("android"):
		var marker:="%d:%d:%.2f"%[selected.x,selected.y,radius]
		if not range_reported.has(marker):
			range_reported[marker]=true;print("SS_NATIVE_PVP_RANGE_DRAW ",selected.x," ",selected.y," ",radius)
# No client-side timer: the exact remaining authoritative gate pulse
# is carried by the snapshot and expires with the real wave spawn.
func gate_pulse_rows()->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	var seen:Dictionary={}
	for raw in state.get("gate_pulses",[]):
		if not raw is Array or raw.size()!=2:continue
		if not (raw[0] is int or raw[0] is float) or not (raw[1] is int or raw[1] is float):continue
		if not is_finite(float(raw[0])) or not is_finite(float(raw[1])):continue
		if float(raw[0])!=floorf(float(raw[0])):continue
		var lane:=int(raw[0]);var remaining:=float(raw[1])
		if lane<0 or lane>=routes.size() or routes[lane].is_empty() or seen.has(lane) or remaining<=0.0 or remaining>SiegeBattle.GATE_SPAWN_PULSE_TIME+.0001:continue
		seen[lane]=true
		result.append({"lane":lane,"cell":routes[lane][0],"alpha":clampf(remaining/SiegeBattle.GATE_SPAWN_PULSE_TIME,0.0,1.0)})
	return result
func gate_pulse_tint(lane:int)->Color:
	match state.get("ruleset"):
		SiegeRankedDuel.CLOCKWORK_RULESET:return Color("#8ffbf0") if lane==0 else Color("#ffd191")
		SiegeRankedDuel.THUNDERFORGE_RULESET:return Color("#ffbd76") if lane==0 else Color("#b6efff")
		SiegeRankedDuel.MOONBRIDGE_RULESET:return Color("#b6efff") if lane==0 else Color("#adc7ff")
		_:return Color("#ffd0ef") if lane==0 else Color("#b6efff")
func draw_gate_pulses(unit:float)->void:
	for row in gate_pulse_rows():
		var at:=point(row.cell);var alpha:=float(row.alpha)
		var radius:=unit*(.20+(1.0-alpha)*.48)
		draw_texture_rect(GATE_PULSE_ART,Rect2(at-Vector2.ONE*radius,Vector2.ONE*(radius*2.0)),false,Color(gate_pulse_tint(int(row.lane)),alpha*(1.0 if cinematic_fx() else .78)))
		if OS.is_debug_build() and OS.has_feature("android") and not gate_pulse_reported.has(int(row.lane)):
			gate_pulse_reported[int(row.lane)]=true;print("SS_NATIVE_PVP_GATE_SPAWN_DRAW ",int(row.lane))
# Exact real team-aid snapshot. Gold travels out for a donor and in
# for the recipient, so it cannot be confused with a shrine heal.
func team_aid_visual()->Dictionary:
	if state.get("team_protocol")!="team-match-v1":return {}
	var support=state.get("support",{})
	if not support is Dictionary:return {}
	var last=support.get("last",{})
	if not last is Dictionary or last.is_empty():return {}
	for key in ["from","to","tick","cost","grant"]:
		var value=last.get(key)
		if not (value is int or value is float) or not is_finite(float(value)) or float(value)!=floorf(float(value)):return {}
	var size:=int(state.get("team_size",0));var seat:=int(state.get("seat",-1));var source:=int(last.from);var target:=int(last.to)
	if size not in [2,4] or seat<0 or seat>=size*2 or source<0 or source>=size*2 or target<0 or target>=size*2 or source==target:return {}
	if (source<size)!=(target<size) or (seat!=source and seat!=target) or int(last.cost)!=75 or int(last.grant)!=60:return {}
	var age:=int(state.get("tick",0))-int(last.tick)
	if age<0 or age>=36 or routes.is_empty() or routes[0].is_empty():return {}
	return {"cell":routes[0][-1],"receiving":seat==target,"amount":60 if seat==target else -75,"progress":float(age)/36.0}
func draw_team_aid(unit:float)->void:
	var info:=team_aid_visual()
	if info.is_empty():return
	var at:=point(info.cell)
	var progress:=float(info.progress);var alpha:=1.0-progress
	var receiving:bool=info.receiving
	var ring:=unit*(.30+(.69*(1.0-progress) if receiving else .69*progress))
	var ink:=Color("#ffd77a")
	draw_arc(at,ring,0,TAU,32,Color(ink,alpha*.86),maxf(2.0,unit*.035),true)
	var count:=8 if cinematic_fx() else 3
	for i in range(count):
		var angle:=float(i)*TAU/float(count)+progress*.9
		var mote:=at+Vector2(cos(angle),sin(angle))*ring
		draw_circle(mote,unit*.045,Color("#fff2bd",alpha))
		draw_circle(mote,unit*.073,Color(ink,alpha*.33))
	var caption:="%+d G"%int(info.amount)
	var font:=get_theme_default_font()
	var pixels:=maxi(15,roundi(unit*.32))
	var w:=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
	var text_pos:=Vector2(clampf(at.x-w*.5,2.0,maxf(2.0,size.x-w-2)),maxf(float(pixels),at.y-unit*(.56+progress*.3)))
	draw_string(font,text_pos,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,Color(ink,alpha))
	if OS.is_debug_build() and OS.has_feature("android"):
		var event_tick:=int(state.support.last.tick)
		if team_aid_drawn_tick!=event_tick:
			team_aid_drawn_tick=event_tick;print("SS_NATIVE_TEAM_AID_DRAW ",int(info.amount))

func _draw()->void:
	if catalog.is_empty():return
	dynamic_draw_count+=1
	var tile:=tile_size()
	var unit:=minf(tile.x,tile.y)
	draw_gate_pulses(unit)
	draw_ritual_arrivals(unit)
	draw_ranked_shrine_status(unit)
	draw_team_aid(unit)
	draw_selected_range()
	for t in state.get("towers",[]):
		var at:=point(Vector2(t.x,t.y))
		draw_circle(at+Vector2(0,unit*.26),unit*.30,Color(0,0,0,.58))
		draw_ranked_guardian_cue(t,at,unit)
		var guardian_art:=unit_art(t.kind,int(t.pose))
		draw_actor_facing(guardian_art,at+guardian_cue_offset(t,unit),guardian_extent(t.kind,unit),t,str(t.kind))
		if t.kind=="prism" and guardian_art!=null and OS.is_debug_build() and OS.has_feature("android"):
			var pose:=maxi(0,int(t.pose))
			if not prism_hd_pose_reported.has(pose):
				prism_hd_pose_reported[pose]=true
				print("SS_NATIVE_PVP_PRISM_HD_DRAW ",pose," ",guardian_art.get_width()," ",guardian_art.get_height())
		SiegeGuardianTierFX.draw_seal(self,at,unit,t.level)
		if OS.is_debug_build() and OS.has_feature("android") and SiegeGuardianTierFX.valid_level(t.level):
			var key:=Vector2i(int(t.x),int(t.y))
			if guardian_tier_reported.get(key,0)!=int(t.level):
				guardian_tier_reported[key]=int(t.level)
				print("SS_NATIVE_PVP_TIER_SEAL ",key.x," ",key.y," ",int(t.level))
	for link in state.get("ward_links",[]):
		var source_point:=point(Vector2(link.x,link.y));var target_point:=point(Vector2(link.tx,link.ty))
		if source_point.distance_to(target_point)<1.0:continue
		draw_line(source_point,target_point,Color(.94,.66,.30,.65),maxf(1.0,unit*.045),true)
		draw_line(source_point,target_point,Color(.95,.90,.65,.90),1.0,true)
		draw_arc(target_point,unit*.33,0,TAU,24,Color(.94,.66,.30,.72),1.8,true)
	for e in state.get("enemies",[]):
		var at:=point(Vector2(e.x,e.y))
		var extent:=enemy_extent(e.kind,unit)
		if e.kind=="warden":draw_warden_status(e,at,unit)
		draw_circle(at+Vector2(0,unit*.25),unit*.24,Color(0,0,0,.48))
		if float(e.shield)>0.0:
			draw_arc(at,extent*.47,0,TAU,32,Color(.48,.82,1.0,.83),2.2,true)
			if e.kind=="titan":
				draw_arc(at,extent*.52,-PI*.5,-PI*.5+TAU*titan_shield_fraction(e),32,Color(.75,.91,1.0,.95),3.0,true)
		draw_set_transform(at,0.0,Vector2(enemy_facing(e),1))
		var rendered_enemy:=enemy_art(e.kind,float(e.progress),float(e.shield),int(e.get("tempest_pose",e.get("chrono_pose",e.get("hourglass_pose",-1)))))
		draw_actor(rendered_enemy,Vector2.ZERO,extent)
		if OS.is_debug_build() and OS.has_feature("android") and e.kind in ["cog","hourglass"] and rendered_enemy!=null:
			var path:=rendered_enemy.resource_path.get_file()
			if (path.begins_with("cog-revenant-walk-") or path.begins_with("hourglass-sprite-action-")) and not guardian_fx_queued.has("draw_"+path):
				guardian_fx_queued["draw_"+path]=true;print("SS_NATIVE_PVP_SPECIALIST_ART_DRAW ",path)
		draw_set_transform(Vector2.ZERO)
		if e.kind=="cog":draw_cog_guard(e,at,extent)
		if e.kind=="hourglass":
			var status:Array=e.get("hourglass_fx",[])
			if status.size()==2 and str(status[0]) in ["charge","surge","slowed"]:
				var lane:=clampi(int(e.lane),0,routes.size()-1)
				SiegeHourglassFX.draw(self,at,extent*.78,SiegeTempestFX.route_direction(routes[lane],float(e.progress),tile),str(status[0]),float(status[1]))
				if OS.is_debug_build() and OS.has_feature("android") and hourglass_phase_reported.get(int(e.id),"")!=status[0]:
					hourglass_phase_reported[int(e.id)]=str(status[0]);print("SS_NATIVE_PVP_HOURGLASS_FX_DRAW ",status[0])
		if e.kind=="titan" and float(e.shield)<=0.0 and rendered_enemy!=null and rendered_enemy.resource_path.contains("titan-fractured") and OS.is_debug_build() and OS.has_feature("android"):
			if not titan_fractured_reported.has(int(e.id)):
				titan_fractured_reported[int(e.id)]=true
				print("SS_NATIVE_PVP_TITAN_FRACTURED_DRAW ",int(e.id))
		if e.kind=="tempest":
			var fx:Array=e.get("tempest_fx",[])
			if fx.size()==3:
				var lane:=clampi(int(e.lane),0,routes.size()-1)
				var heading:=SiegeTempestFX.route_direction(routes[lane],float(e.progress),tile)
				SiegeTempestFX.draw(self,at,extent*.72,heading,float(fx[0]),float(fx[1]),float(fx[2]))
				if OS.is_debug_build() and OS.has_feature("android"):
					var phase:=SiegeTempestFX.phase(float(fx[0]),float(fx[1]),float(fx[2]))
					if tempest_draw_phase.get(int(e.id),"")!=phase:
						tempest_draw_phase[int(e.id)]=phase
						if not phase.is_empty():print("SS_NATIVE_PVP_TEMPEST_FX_DRAW ",phase)
		if e.kind=="chronarch":
			var fx:Array=e.get("chrono_fx",[])
			if fx.size()==4:
				SiegeChronarchFX.draw(self,at,tile,extent*.72,float(fx[0]),int(fx[1]),float(fx[2]),float(fx[3]))
				if OS.is_debug_build() and OS.has_feature("android"):
					var phase:=SiegeChronarchFX.phase(float(fx[0]),float(fx[2]),float(fx[3]))
					if chronarch_draw_phase.get(int(e.id),"")!=phase:
						chronarch_draw_phase[int(e.id)]=phase
						if not phase.is_empty():print("SS_NATIVE_PVP_CHRONARCH_FX_DRAW ",phase)
		var bar:=enemy_bar_rect(at,extent,unit)
		if e.kind=="titan" and float(e.shield)>0.0:
			var ward:=Rect2(bar.position+Vector2(0,bar.size.y+1.0),bar.size)
			draw_rect(ward,Color("#173354"));ward.size.x*=titan_shield_fraction(e);draw_rect(ward,Color("#9de9ff"))
		draw_rect(bar,Color("#391b2c"))
		bar.size.x*=clampf(float(e.hp)/maxf(1.0,float(e.max_hp)),0.0,1.0);draw_rect(bar,Color("#f2999f"))
	draw_titan_shatters(unit)
	draw_titan_arrivals(unit)
	draw_ritual_arrival_badge(unit)
	var hero=state.get("hero",{})
	if not hero.is_empty():draw_hero_snapshot(hero,unit)
	for p in state.get("projectiles",[]):
		draw_ranked_projectile(p,unit)
	for fx in visible_attack_effects():
		var ink:=Color.from_string(str(fx.color),Color.WHITE)
		ink.a=clampf(float(fx.time)/maxf(.01,float(fx.duration)),0.0,1.0)*.8
		if fx.kind=="skill":
			if ranked_spell_art(fx):draw_ranked_spell(fx,unit)
			else:draw_arc(point(Vector2(fx.tx,fx.ty)),unit*float(fx.radius),0,TAU,48,ink,3,true)
		elif fx.kind=="hero" or fx.kind=="blade":draw_ranked_sword(fx,unit)
		elif draw_ranked_shrine_impact(fx,unit):pass
		elif draw_ranked_guardian_fx(fx,unit):pass
		elif Vector2(fx.x,fx.y).distance_to(Vector2(fx.tx,fx.ty))>.05:draw_line(point(Vector2(fx.x,fx.y)),point(Vector2(fx.tx,fx.ty)),ink,3,true)
		else:draw_arc(point(Vector2(fx.tx,fx.ty)),unit*.25,0,TAU,24,ink,2,true)
	for ghost in visible_defeats():
		draw_ranked_defeat(ghost,unit)
		if final_visual_active and not final_visual_reported and OS.is_debug_build() and OS.has_feature("android"):
			final_visual_reported=true;print("SS_NATIVE_PVP_FINAL_DEFEAT_DRAW ",str(ghost[0]))
	draw_team_gate_callout(unit)
	if selected.x>=0:draw_rect(Rect2(Vector2(selected)*tile,tile).grow(-2),Color("#ffdda4"),false,3)
func cancel_camera_gesture()->void:
	camera_pointer=-2;camera_dragged=false;camera_delta=Vector2.ZERO
func set_camera_touch(enabled:bool)->void:
	camera_touch=enabled;cancel_camera_gesture()
func emit_grid_tap(pos:Vector2)->void:
	var tile:=tile_size()
	if tile.x<=0 or tile.y<=0:return
	var cell:=Vector2i(floori(pos.x/tile.x),floori(pos.y/tile.y))
	if cell.x>=0 and cell.x<10 and cell.y>=0 and cell.y<8:tile_pressed.emit(cell)
var camera_press_point:Vector2=Vector2.ZERO
func camera_press(pointer:int,at:Vector2=Vector2.ZERO)->void:
	if camera_pointer!=-2:
		if camera_pointer!=pointer:camera_dragged=true # multitouch never becomes a placement
		return
	camera_pointer=pointer;camera_dragged=false;camera_delta=Vector2.ZERO;camera_press_point=at
func camera_drag(pointer:int,delta:Vector2)->void:
	if camera_pointer!=pointer:return
	if camera_dragged:pan_requested.emit(delta);return
	camera_delta+=delta
	if camera_delta.length()>=CAMERA_DRAG_THRESHOLD:
		camera_dragged=true;pan_requested.emit(camera_delta);camera_delta=Vector2.ZERO
func camera_release(pointer:int,pos:Vector2)->void:
	if camera_pointer!=pointer:return
	var tap:=not camera_dragged
	camera_pointer=-2;camera_dragged=false;camera_delta=Vector2.ZERO
	if tap:emit_grid_tap(pos)
	else:camera_gesture_finished.emit()
func _gui_input(event:InputEvent)->void:
	# Android delivers screen touch and an emulated mouse pair for one
	# finger. The synthetic pair must not look like a second pointer.
	# Actual touch below remains authoritative; real desktop mouse is kept.
	if event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION:
		accept_event();return
	if not camera_touch:
		if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
			emit_grid_tap(event.position);accept_event()
		return
	# Zoom uses release-to-place: a drag never deploys a guardian or
	# fires a spell at the initial press. Full-board input is unchanged.
	if event is InputEventScreenTouch:
		if event.canceled:
			if camera_pointer==event.index:cancel_camera_gesture()
			accept_event();return
		if event.pressed:camera_press(event.index,event.position)
		else:camera_release(event.index,event.position)
		accept_event()
	elif event is InputEventScreenDrag:
		camera_drag(event.index,event.relative);accept_event()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:camera_press(-1,event.position)
		else:camera_release(-1,event.position)
		accept_event()
	elif event is InputEventMouseMotion and camera_pointer==-1:
		camera_drag(-1,event.relative);accept_event()
