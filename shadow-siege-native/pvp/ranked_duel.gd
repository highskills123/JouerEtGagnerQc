class_name SiegeRankedDuel
extends RefCounted
## Authoritative shared-rules duel core. Only the server owns these boards.
## No campaign, purchase, cosmetic or device-supplied score enters a match.
const RULESET:String="crossroads-ranked-v2"
const MOONBRIDGE_RULESET:String="moonbridge-ranked-v1"
const THUNDERFORGE_RULESET:String="thunderforge-ranked-v1"
const CLOCKWORK_RULESET:String="clockwork-ranked-v1"
var ruleset:String=RULESET
const SEASON:String="preseason-2"
const TICK_RATE:int=30
const MAX_TICKS:int=TICK_RATE*300
const BUILD_TICKS:int=TICK_RATE*18
const ACTIONS_PER_TICK:int=6
const GUARDIAN_CAPACITY:int=12
const KIT:Array[String]=["blade","frost","spirit","flame","prism","tide","glacier","thunder"]
const ALLOWED:Dictionary={"place":["seq","op","x","y","kind"],"upgrade":["seq","op","x","y"],"sell":["seq","op","x","y"],"priority":["seq","op","x","y","priority"],"move":["seq","op","x","y"],"cast":["seq","op","x","y"],"ready":["seq","op"]}
var boards:Array[SiegeBattle]=[]
var tick:int=0
var build_left:Array[int]=[BUILD_TICKS,BUILD_TICKS]
var combat_ticks:Array[int]=[0,0]
var next_seq:Array[int]=[0,0]
var action_tick:Array[int]=[-1,-1]
var action_count:Array[int]=[0,0]
var finished:bool=false
var winner:int=-2 # -2 active, -1 draw, 0/1 winning seat
var result:Dictionary={}
var sound_events:Array[Array]=[[],[]]
var sound_serial:Array[int]=[0,0]
var scout_wave:Array[int]=[-1,-1]
var scout_data:Array[Array]=[[],[]]
var titan_seen:Array[Dictionary]=[{},{}]
var titan_arrival_events:Array[Array]=[[],[]]
const TITAN_ARRIVAL_TICKS:int=27

func _init(catalog:Dictionary,arena_ruleset:String=RULESET)->void:
	# Only a trusted server/isolated practice constructor may select this.
	# Matchmaking still defaults to Crossroads; clients cannot request a map.
	assert(arena_ruleset in [RULESET,MOONBRIDGE_RULESET,THUNDERFORGE_RULESET,CLOCKWORK_RULESET])
	ruleset=arena_ruleset
	for seat in range(2):
		var realm:int=13 if ruleset==CLOCKWORK_RULESET else (2 if ruleset==THUNDERFORGE_RULESET else (1 if ruleset==MOONBRIDGE_RULESET else 0))
		var b:=SiegeBattle.new(catalog.duplicate(true),realm,"normal","akira")
		if ruleset==CLOCKWORK_RULESET:b.configure_clockwork_competitive()
		elif ruleset==THUNDERFORGE_RULESET:b.configure_thunderforge_trial()
		elif ruleset==MOONBRIDGE_RULESET:b.configure_moonbridge_trial()
		else:b.configure_crossroads_trial()
		b.guardian_access={}
		for kind in KIT:b.guardian_access[kind]=true
		b.guardian_capacity=GUARDIAN_CAPACITY
		b.combat_sound.connect(capture_sound.bind(seat))
		boards.append(b)

func capture_sound(kind:String,seat:int)->void:
	if seat<0 or seat>1:return
	sound_serial[seat]+=1
	sound_events[seat].append({"id":sound_serial[seat],"tick":tick,"kind":kind})
	if sound_events[seat].size()>16:sound_events[seat].pop_front()
func recent_sounds(seat:int)->Array:
	var recent:Array=[]
	for event in sound_events[seat]:
		if tick-int(event.tick)<=18:recent.append(event)
	return recent
func observe_titan_arrivals(seat:int,b:SiegeBattle)->void:
	# The arrival is observed only after the actual server simulation spawns
	# the heavy foe. This does not affect its hp, path, speed or scoring.
	if b.wave<3:return
	for e in b.enemies:
		if e.type!="titan" or e.hp<=0.0 or titan_seen[seat].has(int(e.id)):continue
		titan_seen[seat][int(e.id)]=true
		var at:=b.point(e)
		titan_arrival_events[seat].append({"id":int(e.id),"tick":tick,"lane":int(e.lane),"x":at.x,"y":at.y})
		if titan_arrival_events[seat].size()>3:titan_arrival_events[seat].pop_front()
		capture_sound("boss_arrival",seat)
func recent_titan_arrivals(seat:int)->Array:
	var recent:Array=[]
	for event in titan_arrival_events[seat]:
		if tick-int(event.tick)<TITAN_ARRIVAL_TICKS:recent.append(event)
	return recent
func exact_int(value:Variant,lo:int,hi:int)->bool:
	if value is int:return value>=lo and value<=hi
	if value is float:return is_finite(value) and value==floor(value) and value>=lo and value<=hi
	return false

func reject(reason:String)->Dictionary:return {"ok":false,"reason":reason}
# seat is trusted session information, NOT a client-provided user id.
func submit(seat:int,command:Variant)->Dictionary:
	if finished or seat<0 or seat>1:return reject("closed")
	if not command is Dictionary:return reject("bad_command")
	var op=command.get("op")
	if not op is String or not ALLOWED.has(op):return reject("unknown_action")
	if command.size()!=ALLOWED[op].size():return reject("bad_fields")
	for key in command:
		if key not in ALLOWED[op]:return reject("bad_fields")
	if not exact_int(command.get("seq"),0,MAX_TICKS*ACTIONS_PER_TICK) or int(command.seq)!=next_seq[seat]:return reject("sequence")
	if action_tick[seat]!=tick:action_tick[seat]=tick;action_count[seat]=0
	if action_count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	action_count[seat]+=1
	next_seq[seat]+=1 # Valid envelope consumes one sequence even if action is not legal.
	var b:=boards[seat]
	if b.phase in ["won","lost"]:return {"ok":false,"reason":"board_closed","seq":next_seq[seat]}
	var accepted:=false
	if op=="ready":
		accepted=b.begin_wave()
	else:
		if not exact_int(command.get("x"),0,9) or not exact_int(command.get("y"),0,7):return {"ok":false,"reason":"bad_cell","seq":next_seq[seat]}
		var cell:=Vector2i(int(command.x),int(command.y))
		match op:
			"place":
				var kind=command.get("kind")
				accepted=kind is String and kind in KIT and b.place(cell,kind)
			"upgrade":accepted=b.upgrade(cell)
			"sell":accepted=b.sell(cell)
			"priority":
				var priority=command.get("priority")
				accepted=priority is String and priority in SiegeBattle.PRIORITIES and b.set_priority(cell,priority)
			"move":accepted=b.move_hero(cell)
			"cast":accepted=b.cast(cell)
	return {"ok":accepted,"reason":"" if accepted else "illegal","seq":next_seq[seat]}

func score_for(seat:int)->Array[int]:
	var b:=boards[seat]
	var completed:=b.wave if b.phase in ["build","won"] else maxi(0,b.wave-1)
	# This lexicographic score rewards wave progress, then actual shrine health,
	# then actual kills. No client clocks, gold, connection latency or cosmetics.
	return [completed,b.lives,b.kills]
func compare_scores(a:Array[int],b:Array[int])->int:
	for i in range(3):
		if a[i]>b[i]:return 0
		if b[i]>a[i]:return 1
	return -1
func queued_forecast(seat:int)->Array:
	var b:=boards[seat]
	if b.phase!="build":return []
	if scout_wave[seat]!=b.wave:
		scout_wave[seat]=b.wave
		# Cache the exact queue summary once per build wave. Server owns every
		# enemy count, route assignment and tactical hint.
		scout_data[seat]=b.next_wave_intel()
	var result:Array=[]
	for row in scout_data[seat]:
		result.append({"type":row.type,"count":row.count,"lanes":row.lanes})
	return result
func relocation_state(b:SiegeBattle)->Dictionary:
	var fx:=b.hero_relocation_fx
	if fx.is_empty():return {}
	var age:=1.0-clampf(float(fx.time)/b.HERO_RELOCATION_FX_TIME,0.0,1.0)
	var route:Array[Array]=[]
	for cell in fx.get("route",[]):route.append([int(cell.x),int(cell.y)])
	return {"time":float(fx.time),"duration":b.HERO_RELOCATION_FX_TIME,"pose":clampi(floori(age*4.0),0,3),"origin":[fx.origin.x,fx.origin.y],"target":[fx.target.x,fx.target.y],"route":route}
static func guardian_facing(b:SiegeBattle,t:Dictionary,pose:int)->int:
	if pose<0:return 1
	var kind:String=t.type
	match kind:
		"blade":
			if b.blade_strikes.has(t.id) and float(b.blade_strikes[t.id].target.x)<float(t.cell.x):return -1
		"spirit","frost","flame":
			if b.archer_draws.has(t.id) and float(b.archer_draws[t.id].target.x)<float(t.cell.x):return -1
		"prism":
			if pose>0:return int(b.prism_direction(t))
		"thunder":
			if pose>0:return int(b.thunder_direction(t))
		"tide":
			if pose>0:return int(b.tide_direction(t))
		"glacier":
			if pose>0:return int(b.glacier_direction(t))
	return 1
static func hero_facing(b:SiegeBattle)->int:
	return -1 if not b.hero_swing.is_empty() and float(b.hero_swing.target.x)<float(b.hero_swing.origin.x) else 1
const PVP_DEFEAT_LIMIT:int=8
func defeat_visuals(b:SiegeBattle)->Array:
	var result:Array=[]
	# Boss death cannot be hidden by multiple simultaneous small enemies.
	for boss_first in [true,false]:
		for i in range(b.defeat_fx.size()-1,-1,-1):
			var g:Dictionary=b.defeat_fx[i]
			if bool(g.boss)!=boss_first or float(g.time)<=0.0:continue
			result.append([str(g.type),int(g.id),float(g.position.x),float(g.position.y),float(g.progress),int(g.lane),float(g.time),float(g.duration),bool(g.boss),float(g.get("shield",0.0))])
			if result.size()>=PVP_DEFEAT_LIMIT:return result
	return result
## Read-only snapshot projection. The original gameplay lantern_source
## remains authoritative; reuse its exact candidate criteria and order,
## but calculate each active warden's position once per snapshot.
static func snapshot_ward_sources(b:SiegeBattle)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	for e in b.enemies:
		if e.type=="warden" and e.hp>0 and e.freeze<=0 and e.ward_muted<=0:
			result.append({"id":e.id,"position":b.point(e)})
	return result
static func projected_ward_link(e:Dictionary,pos:Vector2,sources:Array[Dictionary])->Dictionary:
	if sources.is_empty() or e.hp<=0 or e.type=="warden" or e.type in SiegeBattle.BOSS_TYPES:return {}
	for source in sources:
		var origin:Vector2=source.position
		if pos.distance_to(origin)<=1.6:
			return {"from_id":source.id,"to_id":e.id,"x":origin.x,"y":origin.y,"tx":pos.x,"ty":pos.y}
	return {}
func state_for(seat:int)->Dictionary:
	if seat<0 or seat>1:return {}
	var b:=boards[seat]
	var own_towers:Array[Dictionary]=[]
	for t in b.towers:
		var pose:int=-1
		match str(t.type):
			"blade":pose=b.blade_frame(t.id)
			"spirit","frost","flame":pose=b.archer_frame(t.id)
			"prism":pose=b.prism_pose(t)
			"thunder":pose=b.thunder_pose(t)
			"tide":pose=b.tide_pose(t)
			"glacier":pose=b.glacier_pose(t)
		var row:Dictionary={"x":t.cell.x,"y":t.cell.y,"kind":t.type,"level":t.level,"priority":t.priority,"pose":pose,"range":b.guardian_range(t),"upgrade_cost":b.upgrade_price_for_tower(t),"sell_value":b.sell_value_for_tower(t)}
		# Read-only next-level preview uses the same live battle formulas.
		# Only show preparation previews to keep combat snapshots lean.
		if b.phase=="build" and int(row.upgrade_cost)>=0:
			var next:=t.duplicate();next.level=int(t.level)+1
			row["upgrade_preview"]=[b.guardian_range(next),b.guardian_interval(t),b.guardian_interval(next)]
		# Right-facing is the existing default; transmit only actual left
		# attack orientation to keep old observers and snapshots compatible.
		if guardian_facing(b,t,pose)<0:row["face"]=-1
		var cue:Dictionary=b.guardian_cues.get(int(t.id),{})
		if not cue.is_empty() and float(cue.time)>0.0:
			# Real legal deployment or upgrade only, aged by authoritative
			# build/combat ticks. No stale cue after sale or expiry.
			row["cue"]=[str(cue.kind),float(cue.time)]
		own_towers.append(row)
	var own_enemies:Array[Dictionary]=[]
	var ward_links:Array[Dictionary]=[]
	var ward_sources:=snapshot_ward_sources(b)
	for e in b.enemies:
		var pos:=b.point(e)
		var row:Dictionary={"id":e.id,"kind":e.type,"x":pos.x,"y":pos.y,"hp":e.hp,"max_hp":e.max_hp,"shield":e.shield,"progress":e.progress,"lane":e.lane}
		if e.type=="titan":row["max_shield"]=e.max_shield
		if e.type=="cog":row["cog_guarded"]=b.cog_guarded(e)
		if e.type=="hourglass":
			var visual:=b.hourglass_visual_state(e)
			row["hourglass_fx"]=[visual.get("phase","idle"),visual.get("remaining",0.0)]
			row["hourglass_pose"]=SiegeHourglassFX.pose_for_phase(str(visual.get("phase","idle")))
		if e.type=="tempest":
			row["tempest_pose"]=SiegeBattle.tempest_action_pose(e)
			row["tempest_fx"]=[float(e.tempest_charge),float(e.tempest_dash),float(e.get("tempest_ground_fx",0.0))]
		if e.type=="chronarch":
			row["chrono_pose"]=SiegeBattle.chronarch_action_pose(e)
			row["chrono_fx"]=[float(e.chrono_charge),e.chrono_sources.size(),float(e.get("chrono_break_fx",0.0)),float(e.get("chrono_lock_fx",0.0))]
		if e.type=="warden":
			row["ward_state"]="frozen" if e.freeze>0.0 else ("muted" if e.ward_muted>0.0 else "active")
		own_enemies.append(row)
		if not ward_sources.is_empty():
			var link:=projected_ward_link(e,pos,ward_sources)
			if not link.is_empty():ward_links.append(link)
	var projectiles:Array[Dictionary]=[]
	for arrow in b.arrows:
		projectiles.append({"x":arrow.position.x,"y":arrow.position.y,"px":arrow.previous.x,"py":arrow.previous.y,"kind":arrow.source.type,"tx":arrow.target.x,"ty":arrow.target.y,"ox":arrow.origin.x,"oy":arrow.origin.y})
	var effects:Array[Dictionary]=[]
	for fx in b.attack_fx:
		var visual:Dictionary={"x":fx.origin.x,"y":fx.origin.y,"tx":fx.target.x,"ty":fx.target.y,"kind":fx.kind,"color":fx.color.to_html(),"time":fx.time,"duration":fx.duration,"radius":fx.radius}
		if fx.kind=="shrine_hit" and int(fx.get("loss",0))>0:visual["loss"]=int(fx.loss)
		if fx.get("hero_spell","")=="akira":
			var contacts:Array[Array]=[]
			for p in fx.get("hit_points",PackedVector2Array()):
				if contacts.size()>=8:break
				contacts.append([p.x,p.y])
			visual["hero_spell"]="akira";visual["contacts"]=contacts;visual["hit_total"]=fx.get("hit_total",0)
		effects.append(visual)
	var hero_visual:Dictionary={"x":b.hero_cell.x,"y":b.hero_cell.y,"skill_cd":b.skill_cd,"pose":b.swing_frame(),"movement":relocation_state(b)}
	if hero_facing(b)<0:hero_visual["face"]=-1
	var snapshot:Dictionary={"ruleset":ruleset,"season":SEASON,"tick":tick,"seat":seat,"phase":b.phase,"wave":b.wave,"gold":b.gold,"lives":b.lives,"kills":b.kills,"build_ticks":build_left[seat],"pending_lanes":b.upcoming_lane_counts(),"active_lanes":b.active_lane_counts(),"forecast":queued_forecast(seat),"next_seq":next_seq[seat],"towers":own_towers,"enemies":own_enemies,"ward_links":ward_links,"sounds":recent_sounds(seat),"hero":hero_visual,"projectiles":projectiles,"effects":effects,"score":score_for(seat),"opponent_score":score_for(1-seat),"combat_ticks":combat_ticks[seat],"opponent_combat_ticks":combat_ticks[1-seat],"finished":finished,"winner":winner}
	# Competitive visibility is deliberately limited to the other board’s
	# actual public phase and wave. Never disclose placement, gold or kit.
	snapshot["opponent_phase"]=boards[1-seat].phase
	snapshot["opponent_wave"]=boards[1-seat].wave
	# Optional, own-board only: genuine queued spawns set the battle timer.
	var gate_pulses:Array[Array]=[]
	for lane in range(2):
		var remaining:=float(b.gate_spawn_pulses.get(lane,0.0))
		if remaining>0.0:gate_pulses.append([lane,remaining])
	if not gate_pulses.is_empty():snapshot["gate_pulses"]=gate_pulses
	# Native battle emits real boss arrivals and its own sound exactly once.
	# Preserve the same time and position; do not synthesize a second sound.
	var ritual_arrivals:Array[Dictionary]=[]
	for arrival in b.boss_arrivals:
		if arrival.type not in ["chronarch","tempest"]:continue
		ritual_arrivals.append({"id":arrival.id,"kind":arrival.type,"lane":arrival.lane,"x":arrival.position.x,"y":arrival.position.y,"time":arrival.time})
	if not ritual_arrivals.is_empty():snapshot["ritual_arrivals"]=ritual_arrivals
	var defeats:=defeat_visuals(b)
	if not defeats.is_empty():snapshot["defeats"]=defeats
	var arrivals:=recent_titan_arrivals(seat)
	if not arrivals.is_empty():snapshot["titan_arrivals"]=arrivals
	return snapshot
# Called only by the authoritative session server after the reconnect grace.
# No network command can invoke this operation.
func forfeit(seat:int)->void:
	if finished or seat not in [0,1]:return
	finished=true;winner=1-seat
	result={"ruleset":ruleset,"season":SEASON,"score_a":score_for(0),"score_b":score_for(1),"winner":winner,"tick":tick,"reason":"disconnect_forfeit"}
func advance_tick()->void:
	if finished:return
	tick+=1
	for seat in range(2):
		var b:=boards[seat]
		if b.phase=="build":
			# Age visual-only cues during preparation without advancing combat.
			b.tick_fx(1.0/TICK_RATE)
			build_left[seat]=maxi(0,build_left[seat]-1)
			if build_left[seat]==0:b.begin_wave()
		elif b.phase=="wave":
			combat_ticks[seat]+=1
			b.step(1.0/TICK_RATE)
			observe_titan_arrivals(seat,b)
			if b.phase=="build":build_left[seat]=BUILD_TICKS
		elif b.phase in ["won","lost"]:
			b.tick_fx(1.0/TICK_RATE) # Visual-only expiry while the rival still plays.
	var terminal:=boards[0].phase in ["won","lost"] and boards[1].phase in ["won","lost"]
	if terminal or tick>=MAX_TICKS:
		finished=true
		var a:=score_for(0);var b:=score_for(1)
		winner=compare_scores(a,b)
		var reason:="score" if winner>=0 else "draw"
		# Only two actual completed identical-score victories use the server's
		# active combat ticks as tiebreak. Build/queue/reconnect time is excluded.
		if winner==-1 and boards[0].phase=="won" and boards[1].phase=="won" and combat_ticks[0]!=combat_ticks[1]:
			winner=0 if combat_ticks[0]<combat_ticks[1] else 1
			reason="combat_time"
		result={"ruleset":ruleset,"season":SEASON,"score_a":a,"score_b":b,"winner":winner,"tick":tick,"reason":reason,"combat_ticks_a":combat_ticks[0],"combat_ticks_b":combat_ticks[1]}
