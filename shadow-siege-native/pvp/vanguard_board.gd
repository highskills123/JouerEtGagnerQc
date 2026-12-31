class_name SiegeVanguardBoard
extends SiegeTowerWarsBoard
## Original Legion-inspired auto-battle. Recruit mobile fighters instead
## of stationary towers, each player's own formation on a genuine route.
## One shared sanctuary, one enemy simulation, earned gold only.
const BOARD_NAME:String="Vanguard Clash"
const PORTRAIT_DUEL:String="emerald-stair"
const FOUNDRY_DUEL:String="obsidian-foundry"
## Two visible sections of the foundry road accelerate unblocked foes.
const FOUNDRY_RUSH_FACTOR:float=1.30
const FOUNDRY_RUSH_CELLS:Array[Vector2i]=[Vector2i(8,7),Vector2i(7,7),Vector2i(6,7),Vector2i(7,12),Vector2i(8,12),Vector2i(9,12)]
var arena_variant:String="classic"
const WAVES:=6
const START_GOLD:=600
const ROSTER_CAP:=8
const MAX_LEVEL:=4
const ROLES:Dictionary={
	"vanguard":{"cost":100,"hp":280.0,"damage":29.0,"range":.70,"interval":.85,"speed":1.55,"block":1,"shield":1.0,"art":"blade"},
	"ranger":{"cost":125,"hp":165.0,"damage":32.0,"range":2.25,"interval":.80,"speed":1.45,"block":0,"shield":1.0,"art":"spirit"},
	"bulwark":{"cost":155,"hp":450.0,"damage":21.0,"range":.72,"interval":1.0,"speed":1.25,"block":2,"shield":1.0,"art":"frost"},
	"arcanist":{"cost":145,"hp":175.0,"damage":36.0,"range":1.90,"interval":1.05,"speed":1.35,"block":0,"shield":1.6,"art":"prism"}
}
# The experimental support roster is explicitly opt-in for casual
# matches. Ranked season 1 uses the unchanged four original roles.
# New Legion Camps combat roster is isolated from all existing Vanguard
# rosters and their wire contract. Only SiegeLegionBoard may recruit these.
const LEGION_SPECS:Dictionary={
	"ironclad":{"cost":180,"hp":520.0,"damage":24.0,"range":.68,"interval":1.2,"speed":1.12,"block":2,"shield":1.0,"art":"blade"},
	"windrunner":{"cost":95,"hp":120.0,"damage":19.0,"range":.66,"interval":.55,"speed":2.15,"block":1,"shield":1.0,"art":"tide"},
	"stormshot":{"cost":160,"hp":205.0,"damage":43.0,"range":2.8,"interval":1.20,"speed":1.25,"block":0,"shield":1.0,"art":"thunder","ranged":true,"arrow":"spirit"},
	"frostbow":{"cost":140,"hp":155.0,"damage":24.0,"range":2.5,"interval":.76,"speed":1.35,"block":0,"shield":1.0,"art":"frost","ranged":true,"arrow":"spirit"},
	"emberseer":{"cost":170,"hp":210.0,"damage":50.0,"range":1.65,"interval":1.42,"speed":1.10,"block":0,"shield":1.25,"art":"flame","ranged":true,"arrow":"frost"},
	"spearwarden":{"cost":125,"hp":250.0,"damage":31.0,"range":.95,"interval":.83,"speed":1.60,"block":1,"shield":1.0,"art":"glacier"},
	"runelord":{"cost":200,"hp":240.0,"damage":56.0,"range":2.05,"interval":1.5,"speed":1.18,"block":0,"shield":2.0,"art":"prism","ranged":true,"arrow":"frost"}
}
const SUPPORT_ROLE:String="dawnkeeper"
const SUPPORT_SPEC:Dictionary={"cost":160,"hp":190.0,"damage":14.0,"range":2.05,"interval":1.25,"speed":1.30,"block":0,"shield":1.0,"art":"prism","heal":45.0,"heal_interval":2.20}
var support_roster:bool=false
var heal_recovery:Dictionary={}
var healing_casts:int=0
var healing_done:float=0.0
static func role_spec(kind:String)->Dictionary:
	return SUPPORT_SPEC if kind==SUPPORT_ROLE else ROLES.get(kind,LEGION_SPECS.get(kind,{}))
static func ranged_role(kind:String)->bool:
	return kind in ["ranger","arcanist",SUPPORT_ROLE] or bool(LEGION_SPECS.get(kind,{}).get("ranged",false))
static func roster(support:bool)->Dictionary:
	var result:=ROLES.duplicate(true)
	if support:result[SUPPORT_ROLE]=SUPPORT_SPEC.duplicate(true)
	return result
func role_allowed(kind:String)->bool:return ROLES.has(kind) or (support_roster and kind==SUPPORT_ROLE)
const PER_LANE:Array=[
	["scout","swift","armor","scout"],
	["armor","hound","shield","healer","swift"],
	["warden","scarab","armor","healer","hound"],
	["hound","shield","armor","warden","swift","scarab"],
	["scarab","armor","warden","healer","hound","shield"],
	["warden","scarab","armor","healer","hound","shield","swift"]
]
var fighters:Array[Dictionary]=[]
var next_fighter_id:int=1
var engaged:Dictionary={}
var enemy_attack_cd:Dictionary={}
var fighter_hits:int=0
var fighter_deaths:int=0
var fighter_distance:float=0
var ranged_launches:int=0
var ranged_impacts:int=0
static func valid_variant(size:int,variant:Variant)->bool:
	return size in [1,2,4] and variant is String and (variant=="classic" or (size==1 and variant in [PORTRAIT_DUEL,FOUNDRY_DUEL]))
static func portrait_variant(variant:String)->bool:return variant in [PORTRAIT_DUEL,FOUNDRY_DUEL]
static func map_name(size:int,variant:String)->String:
	if size>1:return "GRAND CONVERGENCE"
	match variant:
		PORTRAIT_DUEL:return "EMERALD STAIR"
		FOUNDRY_DUEL:return "OBSIDIAN FOUNDRY"
	return "CLASSIC DUEL"
static func map_extent(size:int,variant:String)->Vector2i:
	if size>1:return Vector2i(27,27)
	match variant:
		PORTRAIT_DUEL:return Vector2i(13,17)
		FOUNDRY_DUEL:return Vector2i(15,19)
	return Vector2i(21,13)
static func shrine_cell(size:int,variant:String)->Vector2i:
	if size>1:return Vector2i(13,13)
	match variant:
		PORTRAIT_DUEL:return Vector2i(6,16)
		FOUNDRY_DUEL:return Vector2i(7,18)
	return Vector2i(20,6)
static func solo_route(variant:String)->Array[Vector2]:
	match variant:
		PORTRAIT_DUEL:return portrait_route()
		FOUNDRY_DUEL:return foundry_route()
	return duel_route()
func _init(catalog:Dictionary,size:int,variant:String="classic",support:bool=false)->void:
	super(catalog,2 if size==1 else size)
	assert(valid_variant(size,variant))
	support_roster=support;arena_variant=variant;team_size=size;extent=map_extent(size,variant)
	shrine=shrine_cell(size,variant)
	map=map.duplicate(true);map.name=BOARD_NAME;map.waves=WAVES;map.scale=1.10
	map.waveQueues=[]
	for i in range(WAVES):
		var row:Array=[]
		for kind in base_wave_per_lane(i+1):
			for lane in range(size):row.append(kind)
		map.waveQueues.append(row)
	path.clear();path_cells.clear();alternate_path.clear();blocked_cells.clear();routes.clear()
	if size==1:routes.append(solo_route(variant))
	else:
		var full:=SiegeGrandEconomyBoard.grand_routes()
		for index in ([0,2] if size==2 else [0,1,2,3]):routes.append(full[index])
	for route in routes:
		for p in route:path_cells[Vector2i(p)]=true
	if variant==FOUNDRY_DUEL:
		path_speed_cells.clear()
		for hot in FOUNDRY_RUSH_CELLS:
			assert(path_cells.has(hot));path_speed_cells[hot]=FOUNDRY_RUSH_FACTOR
	path.assign(routes[0]);map.path=[]
	for p in path:map.path.append([int(p.x),int(p.y)])
	hero_cell=Vector2(shrine);guardian_capacity=0;guardian_access.clear()
	seat_gold.resize(size);seat_gold.fill(START_GOLD)
	max_lives=10*size;lives=max_lives;gold=0;shrine_loss_by_gate.resize(size);shrine_loss_by_gate.fill(0)
## The real public base-wave schedule drives both spawning and previews.
static func base_wave_per_lane(wave_number:int)->Array[String]:
	var result:Array[String]=[]
	if wave_number<1 or wave_number>WAVES:return result
	result.assign(PER_LANE[wave_number-1])
	if wave_number in [3,6]:result.append("sovereign")
	return result
static func duel_route()->Array[Vector2]:
	var result:Array[Vector2]=[]
	for x in range(5):result.append(Vector2(x,6))
	for y in range(5,1,-1):result.append(Vector2(4,y))
	for x in range(5,13):result.append(Vector2(x,2))
	for y in range(3,7):result.append(Vector2(12,y))
	for x in range(13,21):result.append(Vector2(x,6))
	return result
static func portrait_route()->Array[Vector2]:
	var result:Array[Vector2]=[]
	for y in range(4):result.append(Vector2(6,y))
	for x in range(5,1,-1):result.append(Vector2(x,3))
	for y in range(4,8):result.append(Vector2(2,y))
	for x in range(3,11):result.append(Vector2(x,7))
	for y in range(8,12):result.append(Vector2(10,y))
	for x in range(9,5,-1):result.append(Vector2(x,11))
	for y in range(12,17):result.append(Vector2(6,y))
	return result
## Longer winding foundry procession, 47 contiguous cells with eight
## deliberate turns. Both sides use this identical authoritative route.
static func foundry_route()->Array[Vector2]:
	var result:Array[Vector2]=[]
	var waypoints:Array[Vector2i]=[Vector2i(7,0),Vector2i(7,3),Vector2i(11,3),Vector2i(11,7),Vector2i(2,7),Vector2i(2,12),Vector2i(12,12),Vector2i(12,16),Vector2i(7,16),Vector2i(7,18)]
	result.append(Vector2(waypoints[0]))
	for i in range(1,waypoints.size()):
		var at:=waypoints[i-1];var target:=waypoints[i]
		var step:=Vector2i(signi(target.x-at.x),signi(target.y-at.y))
		while at!=target:
			at+=step;result.append(Vector2(at))
	return result
# This is explicitly not a tower mode.
func place(_cell:Vector2i,_kind:String)->bool:return false
func place_for(_seat:int,_cell:Vector2i,_kind:String)->bool:return false
func upgrade_for(_seat:int,_cell:Vector2i)->bool:return false
func sell_for(_seat:int,_cell:Vector2i)->bool:return false
func priority_for(_seat:int,_cell:Vector2i,_priority:String)->bool:return false
func move_hero(_cell:Vector2i)->bool:return false
func cast(_cell:Vector2i)->bool:return false
func fighter_count(seat:int)->int:
	var count:=0
	for f in fighters:
		if int(f.owner)==seat:count+=1
	return count
func formation_slots(seat:int)->Array[int]:
	var slots:Array[int]=[]
	if not valid_seat(seat):return slots
	# Deployment positions on one's own route; preserve the gate and shrine.
	for index in range(4,routes[seat].size()-2):slots.append(index)
	return slots
func fighter_in_slot(seat:int,slot:int)->Dictionary:
	for f in fighters:
		if int(f.owner)==seat and int(f.home)==slot:return f
	return {}
## Role/tier numbers are immutable for the entire ruleset. Reuse them
## across both teams, simulation ticks and accepted projections instead
## of allocating and exponentiating once for every living fighter.
static var fighter_stat_cache:Dictionary={}
func fighter_stats(kind:String,level:int)->Dictionary:
	return role_tier_stats(kind,level)
static func role_tier_stats(kind:String,level:int)->Dictionary:
	if not fighter_stat_cache.has(kind):fighter_stat_cache[kind]={}
	var tiers:Dictionary=fighter_stat_cache[kind]
	if not tiers.has(level):
		var spec:Dictionary=role_spec(kind)
		var row:Dictionary={"hp":float(spec.hp)*(1.0+.60*(level-1)),"damage":float(spec.damage)*(1.0+.54*(level-1)),"range":float(spec.range),"interval":float(spec.interval)*pow(.94,level-1),"speed":float(spec.speed),"block":int(spec.block),"shield":float(spec.shield)}
		row.make_read_only();tiers[level]=row
	return tiers[level]
func recruit(seat:int,slot:int,kind:String)->bool:
	if phase!="build" or not valid_seat(seat) or not role_allowed(kind) or slot not in formation_slots(seat) or fighter_count(seat)>=ROSTER_CAP or not fighter_in_slot(seat,slot).is_empty():return false
	var cost:=int(role_spec(kind).cost)
	if seat_gold[seat]<cost:return false
	seat_gold[seat]-=cost
	var stats:=fighter_stats(kind,1)
	fighters.append({"id":next_fighter_id,"owner":seat,"kind":kind,"home":slot,"progress":float(slot),"level":1,"hp":stats.hp,"max_hp":stats.hp,"cd":0.0,"attack_fx":0.0,"walk":false,"face":1,"spent":cost,"shot_target":-1,"heal_target":-1})
	next_fighter_id+=1;return true
static func role_upgrade_cost(kind:String,level:int)->int:
	var spec:=role_spec(kind)
	return -1 if spec.is_empty() or level<1 or level>=MAX_LEVEL else roundi(float(spec.cost)*(1.20+.50*(level-1)))
func upgrade_price_fighter(seat:int,slot:int)->int:
	var f:=fighter_in_slot(seat,slot)
	return -1 if f.is_empty() else role_upgrade_cost(str(f.kind),int(f.level))
func upgrade_fighter(seat:int,slot:int)->bool:
	if phase!="build" or not valid_seat(seat):return false
	var f:=fighter_in_slot(seat,slot);var cost:=upgrade_price_fighter(seat,slot)
	if cost<0 or seat_gold[seat]<cost:return false
	seat_gold[seat]-=cost;f.level=int(f.level)+1;f.spent=int(f.spent)+cost
	var stats:=fighter_stats(f.kind,int(f.level));f.max_hp=stats.hp;f.hp=stats.hp;return true
func sell_fighter(seat:int,slot:int)->bool:
	if phase!="build" or not valid_seat(seat):return false
	var f:=fighter_in_slot(seat,slot)
	if f.is_empty():return false
	seat_gold[seat]+=floori(float(f.spent)*.60);fighters.erase(f);return true
func begin_wave()->bool:
	if phase!="build" or wave>=int(map.waves):return false
	# Warriors revive at their bought formation only on the next wave.
	engaged.clear();enemy_attack_cd.clear();heal_recovery.clear()
	for f in fighters:
		f.progress=float(f.home);f.hp=float(f.max_hp);f.cd=0.0;f.attack_fx=0.0;f.walk=false;f.face=1;f.shot_target=-1;f.heal_target=-1
	return super()
func fighter_position(f:Dictionary)->Vector2:
	var route:Array[Vector2]=routes[int(f.owner)];var progress:=float(f.progress);var index:=clampi(floori(progress),0,route.size()-2)
	return route[index].lerp(route[index+1],clampf(progress-float(index),0,1))
func closest_foe(f:Dictionary)->Dictionary:
	var target:Dictionary={};var best:=INF
	for e in enemies:
		if e.hp<=0 or int(e.lane)!=int(f.owner):continue
		var d:=absf(float(e.progress)-float(f.progress))
		if d<best or (is_equal_approx(d,best) and not target.is_empty() and float(e.progress)>float(target.progress)):best=d;target=e
	return target
func fighter_by_id(id:int)->Dictionary:
	for f in fighters:
		if int(f.id)==id:return f
	return {}
# Be exact about range, faction and recovery. A Dawnkeeper cannot heal
# itself, another support, a fallen ally, or an ally on a different road.
func fighter_deploying(_f:Dictionary)->bool:return false
func wounded_ally(f:Dictionary)->Dictionary:
	var target:Dictionary={};var best:=1.0
	for ally in fighters:
		if ally.id==f.id or ally.kind==SUPPORT_ROLE or ally.owner!=f.owner or float(ally.hp)<=0.0 or fighter_deploying(ally) or heal_recovery.has(int(ally.id)):continue
		if absf(float(ally.progress)-float(f.progress))>float(SUPPORT_SPEC.range):continue
		var ratio:=float(ally.hp)/float(ally.max_hp)
		if ratio>=.95:continue
		if ratio<best or (is_equal_approx(ratio,best) and not target.is_empty() and int(ally.id)<int(target.id)):target=ally;best=ratio
	return target
static func heal_ceiling(level:int)->float:
	return float(SUPPORT_SPEC.heal)+16.0*(level-1)
func release_heal(f:Dictionary)->void:
	if not support_roster or f.kind!=SUPPORT_ROLE or float(f.hp)<=0.0:return
	var target:=fighter_by_id(int(f.heal_target));f.heal_target=-1
	if target.is_empty() or target.id==f.id or target.kind==SUPPORT_ROLE or target.owner!=f.owner or float(target.hp)<=0.0 or heal_recovery.has(int(target.id)) or absf(float(target.progress)-float(f.progress))>float(SUPPORT_SPEC.range)+.08:return
	var amount:=minf(heal_ceiling(int(f.level)),float(target.max_hp)*.12)
	var actual:=minf(amount,float(target.max_hp)-float(target.hp))
	if actual<=0:return
	target.hp+=actual;heal_recovery[int(target.id)]=1.4;healing_casts+=1;healing_done+=actual
	add_fx(fighter_position(f),fighter_position(target),Color("#b6ffb6"),"vanguard_heal",.38,.45)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_VANGUARD_HEAL ",f.id," ",target.id," ",actual)
func advance_hero_combat(dt:float)->void:
	# Replace the base fixed hero attack with the real moving roster.
	engaged.clear();var block_counts:Dictionary={}
	for id in heal_recovery.keys():
		heal_recovery[id]=float(heal_recovery[id])-dt
		if float(heal_recovery[id])<=0.0:heal_recovery.erase(id)
	for f in fighters:
		if fighter_deploying(f):f.walk=true;continue
		f.attack_fx=maxf(0.0,float(f.attack_fx)-dt);f.walk=false
		if f.hp<=0:f.shot_target=-1;f.heal_target=-1;continue
		var stats:=fighter_stats(str(f.kind),int(f.level))
		f.cd=maxf(0.0,float(f.cd)-dt)
		if f.kind==SUPPORT_ROLE and int(f.heal_target)>=0:
			if float(f.attack_fx)>.135:continue
			release_heal(f);continue
		# A real sword/bow/cast wind-up holds the fighter in place. The third
		# animation pose is the actual release, not just a visual flash.
		if int(f.shot_target)>=0:
			if float(f.attack_fx)>.135:continue
			var shot_id:=int(f.shot_target);f.shot_target=-1
			for foe in enemies:
				if int(foe.id)==shot_id and foe.hp>0:
					if ranged_role(str(f.kind)):launch_warrior_projectile(f,foe,stats)
					elif absf(float(foe.progress)-float(f.progress))<=float(stats.range)+.08:
						hit(foe,float(stats.damage),0.0,false,float(stats.shield));fighter_hits+=1
						var bash:bool=f.kind=="bulwark"
						add_fx(fighter_position(f),point(foe),Color("#a3e9de") if bash else Color("#ffe1b0"),"vanguard_bash" if bash else "vanguard_strike",.25)
						if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_VANGUARD_MELEE_IMPACT ",f.id," ",f.kind," ",foe.id)
					break
			continue
		if float(f.attack_fx)>0.0:continue
		if f.kind==SUPPORT_ROLE and float(f.cd)<=0:
			var ally:=wounded_ally(f)
			if not ally.is_empty():
				f.cd=float(SUPPORT_SPEC.heal_interval);f.attack_fx=.27;f.heal_target=int(ally.id)
				var heading:=fighter_position(ally).x-fighter_position(f).x
				if absf(heading)>.001:f.face=1 if heading>0 else -1
				continue
		var target:=closest_foe(f);var prior:=float(f.progress);var prior_position:=fighter_position(f)
		if target.is_empty():f.progress=move_toward(prior,float(f.home),float(stats.speed)*dt)
		else:
			var distance:=absf(float(target.progress)-prior)
			if distance>float(stats.range):
				var stop:=float(target.progress)+signf(prior-float(target.progress))*float(stats.range)*.87
				f.progress=move_toward(prior,stop,float(stats.speed)*dt)
			distance=absf(float(target.progress)-float(f.progress))
			if distance<=float(stats.range)+.02 and f.cd<=0 and target.hp>0:
				f.cd=float(stats.interval);f.attack_fx=.27
				var horizontal:=point(target).x-fighter_position(f).x
				if absf(horizontal)>.001:f.face=1 if horizontal>0 else -1
				f.shot_target=int(target.id)
		var movement:=absf(float(f.progress)-prior);fighter_distance+=movement
		f.walk=movement>.001
		var horizontal:=fighter_position(f).x-prior_position.x
		if f.walk and absf(horizontal)>.001:f.face=1 if horizontal>0 else -1
	# Each living melee warrior can intercept a bounded number of actual
	# enemies. Incoming enemies retaliate at contact, even against archers.
	var living:Dictionary={}
	for e in enemies:
		if e.hp<=0:continue
		var id:=int(e.id);living[id]=true;var nearest:Dictionary={};var nearest_distance:=INF
		for f in fighters:
			if f.hp<=0 or int(f.owner)!=int(e.lane) or fighter_deploying(f):continue
			var d:=absf(float(e.progress)-float(f.progress))
			if d<=.77 and d<nearest_distance:nearest=f;nearest_distance=d
			var role:Dictionary=role_spec(f.kind);var used:=int(block_counts.get(int(f.id),0))
			if d<=.78 and used<int(role.block) and not engaged.has(id):
				engaged[id]=int(f.id);block_counts[int(f.id)]=used+1
		var timer:=maxf(0.0,float(enemy_attack_cd.get(id,0.0))-dt)
		if timer<=0 and not nearest.is_empty() and float(e.freeze)<=0:
			var damage:=clampf(8.0+.06*float(e.max_hp),10.0,54.0)
			if e.type in BOSS_TYPES:damage+=12.0
			var before:=float(nearest.hp);nearest.hp=maxf(0.0,before-damage)
			if nearest.hp<=0 and before>0:fighter_deaths+=1
			timer=.9;add_fx(point(e),fighter_position(nearest),Color("#f68f78"),"vanguard_retaliation",.22)
		enemy_attack_cd[id]=timer
	for id in enemy_attack_cd.keys():
		if not living.has(id):enemy_attack_cd.erase(id)
func path_speed_multiplier(e:Dictionary)->float:
	if engaged.has(int(e.id)):
		var blocker:=fighter_by_id(int(engaged[int(e.id)]))
		if not blocker.is_empty() and blocker.hp>0:return 0.0
	return super(e)

## Actual ranged damage is deferred until the authoritative moving projectile
## reaches its original living target. A fallen or escaped foe cannot be hit.
func launch_warrior_projectile(f:Dictionary,e:Dictionary,stats:Dictionary)->void:
	var origin:=fighter_position(f);var target:=point(e)
	var duration:=clampf(origin.distance_to(target)/11.0,.12,.22)
	var source:Dictionary={"type":str(LEGION_SPECS.get(str(f.kind),{}).get("arrow","spirit" if f.kind=="ranger" else "frost")),"role":f.kind,"id":int(f.id)}
	arrows.append({"origin":origin,"target":target,"position":origin,"previous":origin,"trace":PackedVector2Array([origin]),"enemy_id":int(e.id),"source":source,"damage":float(stats.damage),"shield_multiplier":float(stats.shield),"duration":duration,"time":duration})
	ranged_launches+=1
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_VANGUARD_RELEASE ",f.id," ",f.kind," ",clampi(floori((1.0-clampf(float(f.attack_fx)/.27,0,1))*4.0),0,3)," ",e.id)
func update_arrows(dt:float)->void:
	for i in range(arrows.size()-1,-1,-1):
		var arrow:=arrows[i];var target:Dictionary={}
		for e in enemies:
			if int(e.id)==int(arrow.enemy_id) and e.hp>0:
				target=e;break
		if not target.is_empty():arrow.target=point(target)
		arrow.time=maxf(0.0,float(arrow.time)-dt);arrow.previous=arrow.position
		arrow.position=Vector2(arrow.origin).lerp(Vector2(arrow.target),1.0-float(arrow.time)/float(arrow.duration))
		record_projectile_trace(arrow)
		if arrow.time<=.000001:
			if not target.is_empty():
				hit(target,float(arrow.damage),0.0,false,float(arrow.shield_multiplier));fighter_hits+=1;ranged_impacts+=1
				if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_VANGUARD_IMPACT ",arrow.source.id," ",arrow.source.role," ",arrow.enemy_id)
				add_fx(arrow.target,arrow.target,Color("#a1edff") if arrow.source.role=="arcanist" else Color("#ffe1b0"),"vanguard_arcane_impact" if arrow.source.role=="arcanist" else "vanguard_arrow_impact",.24,.32)
			arrows.remove_at(i)
