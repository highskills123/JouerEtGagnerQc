class_name SiegeLegionBoard
extends SiegeVanguardBoard
## New ruleset: warriors are purchased on actual pads inside each owned
## construction square and rally to their corresponding lane on combat.
## Draft eligibility and costs are validated by the authoritative board.
var draft_policy:String=SiegeLegionDraft.FREE
var draft_seed:int=0
var owned_pads:Array[Array]=[]
var home_indices:Array[Array]=[]
var choice_cache:Dictionary={}
const KING_START_HP:int=800
const SOLO_KING_START_HP:int=320
const KING_ATTACK_BASE:float=72.0
const KING_UPGRADE_CAP:int=5
var king_upgrades:Dictionary={"attack":0,"health":0,"regen":0}
var king_cd:float=0.0
var king_regen_clock:float=0
var king_enemy_cd:Dictionary={}
var king_attacks:int=0
var king_damage_taken:int=0
var king_attackers:Dictionary={}
var round_king_leaks:Array[int]=[]
var round_damage_start:int=0
const CHAMPIONS:Array[String]=["sovereign","tempest","archivist","chronarch","rimedragon","prismoracle"]

func _init(catalog:Dictionary,policy:String,seed_value:int,rounds:int=SiegeLegionDraft.FULL_WAVES,players:int=4)->void:
	super(catalog,players,"classic",true)
	assert(players in [1,4] and SiegeLegionDraft.valid_policy(policy) and rounds in [6,SiegeLegionDraft.FULL_WAVES])
	draft_policy=policy;draft_seed=seed_value
	round_king_leaks.resize(players);round_king_leaks.fill(0)
	extent=SiegeLegionGeometry.EXTENT if players==4 else SiegeLegionGeometry.SOLO_EXTENT;shrine=SiegeLegionGeometry.SHRINE if players==4 else SiegeLegionGeometry.SOLO_SHRINE
	map.name="Legion Camps" if players==4 else "Legion Duel";map.waves=rounds
	map.waveQueues=[]
	for n in range(1,rounds+1):
		var per_lane:=base_wave(n);var queue_row:Array=[]
		for kind in per_lane:
			for lane in range(team_size):queue_row.append(kind)
		map.waveQueues.append(queue_row)
	max_lives=KING_START_HP if players==4 else SOLO_KING_START_HP;lives=max_lives;hero_cell=Vector2(shrine)
	if players==4:routes=SiegeLegionGeometry.routes()
	else:routes.assign([SiegeLegionGeometry.duel_route()])
	path.clear();path_cells.clear();path_speed_cells.clear()
	for road in routes:
		for cell in road:path_cells[Vector2i(cell)]=true
	path.assign(routes[0]);map.path=[]
	for cell in path:map.path.append([int(cell.x),int(cell.y)])
	for seat in range(players):
		var pads:Array[Vector2i]=SiegeLegionGeometry.pads(seat) if players==4 else SiegeLegionGeometry.duel_pads()
		var homes:Array[int]=[]
		for cell in pads:
			assert(SiegeLegionGeometry.owner_at(cell)==seat and not path_cells.has(cell))
			homes.append(SiegeLegionGeometry.pad_home(seat,cell,routes[seat]))
		owned_pads.append(pads);home_indices.append(homes)
## Original curated thirty-round progression. Quick six is an explicit
## rehearsal; no hard-coded copy of another game's enemy order.
static func base_wave(number:int)->Array[String]:
	if number<1 or number>SiegeLegionDraft.FULL_WAVES:return []
	if number<=6:return SiegeVanguardBoard.base_wave_per_lane(number)
	var source:Array=SiegeVanguardBoard.PER_LANE[(number-1)%6]
	var result:Array[String]=[];result.assign(source)
	var extra:=mini(5,(number-1)/6)
	for i in range(extra):result.append(["armor","hound","shield","scarab","healer"][(number+i)%5])
	if number%5==0:result.append(CHAMPIONS[(number/5-1)%CHAMPIONS.size()])
	return result
func choices_for(seat:int)->Array[String]:
	var upcoming:=mini(int(map.waves),wave+1);var key:=Vector2i(seat,upcoming)
	if not choice_cache.has(key):choice_cache[key]=SiegeLegionDraft.choices(draft_policy,draft_seed,upcoming,seat)
	return choice_cache[key].duplicate()

func role_allowed(kind:String)->bool:return kind in SiegeLegionDraft.POOL
func formation_slots(seat:int)->Array[int]:
	var result:Array[int]=[]
	if not valid_seat(seat):return result
	for i in range(owned_pads[seat].size()):result.append(i)
	return result
func cell_for_slot(seat:int,slot:int)->Vector2i:
	return owned_pads[seat][slot] if valid_seat(seat) and slot in range(owned_pads[seat].size()) else Vector2i(-1,-1)
func slot_at(seat:int,cell:Vector2i)->int:
	return owned_pads[seat].find(cell) if valid_seat(seat) and SiegeLegionGeometry.owner_at(cell)==seat else -1
func fighter_in_slot(seat:int,slot:int)->Dictionary:
	for f in fighters:
		if int(f.owner)==seat and int(f.pad)==slot:return f
	return {}
func recruit(seat:int,slot:int,kind:String)->bool:
	if phase!="build" or not valid_seat(seat) or slot not in formation_slots(seat) or kind not in choices_for(seat) or fighter_count(seat)>=ROSTER_CAP or not fighter_in_slot(seat,slot).is_empty():return false
	var cost:=int(role_spec(kind).cost)
	if seat_gold[seat]<cost:return false
	var home:=int(home_indices[seat][slot]);var stats:=fighter_stats(kind,1)
	assert(home>=4 and home<routes[seat].size()-2)
	seat_gold[seat]-=cost
	fighters.append({"id":next_fighter_id,"owner":seat,"kind":kind,"pad":slot,"home":home,"progress":float(home),"level":1,"hp":stats.hp,"max_hp":stats.hp,"cd":0.0,"attack_fx":0.0,"walk":false,"face":1,"spent":cost,"shot_target":-1,"heal_target":-1})
	next_fighter_id+=1
	return true
func fighter_position(f:Dictionary)->Vector2:
	if phase=="build":return Vector2(cell_for_slot(int(f.owner),int(f.pad)))
	if fighter_deploying(f):return Vector2(f.deploy_at)
	return super(f)

func upgrade_king(kind:String)->bool:
	if phase!="build" or not king_upgrades.has(kind) or int(king_upgrades[kind])>=KING_UPGRADE_CAP:return false
	king_upgrades[kind]=int(king_upgrades[kind])+1
	if kind=="health":
		var bonus:=80 if team_size==4 else 40
		max_lives+=bonus;lives=mini(max_lives,lives+bonus)
	return true
func king_upgrade_price(kind:String)->int:
	return 100+20*int(king_upgrades[kind]) if king_upgrades.has(kind) and int(king_upgrades[kind])<KING_UPGRADE_CAP else -1
func at_king(e:Dictionary)->bool:return float(e.progress)>=float(routes[int(e.lane)].size())-2.25
func path_speed_multiplier(e:Dictionary)->float:
	# Leaks stop before the King and actually fight him, not vanish for
	# a fixed leak number. Existing non-Legion boards keep original leaks.
	return 0.0 if at_king(e) else super(e)
func closest_foe(f:Dictionary)->Dictionary:
	var own:=super(f)
	if not own.is_empty() or team_size==1:return own
	var nearest:Dictionary={};var best:=INF
	for e in enemies:
		# Cleared sectors can rally through the actual common corridor to
		# assist allied leaks, without targeting anyone's private square.
		if float(e.hp)<=0 or float(e.progress)<38.0:continue
		var distance:=absf(float(e.progress)-float(f.progress))
		if distance<best:best=distance;nearest=e
	return nearest
func fighter_deploying(f:Dictionary)->bool:return phase=="wave" and not bool(f.get("deployed",true))
func begin_wave()->bool:
	king_cd=0;king_enemy_cd.clear();king_regen_clock=0
	if not super():return false
	round_king_leaks.fill(0);round_damage_start=king_damage_taken
	# Towers become walking fighters on the owned pad. Movement actually
	# traverses the field to the assigned lane before any combat can occur.
	for f in fighters:
		f["deploy_at"]=Vector2(cell_for_slot(int(f.owner),int(f.pad)));f["deployed"]=false
	return true
func advance_deployment(dt:float)->void:
	for f in fighters:
		if not fighter_deploying(f):continue
		var start:=Vector2(f.deploy_at);var target:=Vector2(routes[int(f.owner)][int(f.home)])
		var next:=start.move_toward(target,float(fighter_stats(str(f.kind),int(f.level)).speed)*2.15*dt)
		if absf(next.x-start.x)>.001:f.face=1 if next.x>start.x else -1
		f.deploy_at=next
		if next.distance_to(target)<.001:f.deployed=true;f.progress=float(f.home)

func king_pose()->int:
	if lives<=0 or phase!="wave":return 0
	if king_cd>.49:return 2 # actual strike already dealt by server
	if king_cd>.29:return 3
	if king_cd<=.15 and enemies.any(func(e):return float(e.hp)>0 and at_king(e)):return 1
	return 0

func advance_hero_combat(dt:float)->void:
	advance_deployment(dt)
	super(dt)
	king_cd=maxf(0.0,king_cd-dt)
	var near:Dictionary={};var active:Array[Dictionary]=[]
	for e in enemies:
		if float(e.hp)>0 and at_king(e):
			active.append(e);near[int(e.id)]=true
			if not king_attackers.has(int(e.id)):
				king_attackers[int(e.id)]=true;round_king_leaks[int(e.lane)]+=1
	if not active.is_empty():
		king_regen_clock=0
		if king_cd<=0 and lives>0:
			var target:Dictionary=active[0]
			for e in active:
				if float(e.progress)>float(target.progress):target=e
			hit(target,KING_ATTACK_BASE+12.0*int(king_upgrades.attack))
			king_attacks+=1;king_cd=.65
			add_fx(Vector2(shrine),point(target),Color("#fff0b4"),"legion_king_strike",.32,.5)
		for e in active:
			if float(e.hp)<=0 or float(e.freeze)>0 or lives<=0:continue
			var id:=int(e.id);var remain:=maxf(0.0,float(king_enemy_cd.get(id,0.0))-dt)
			if remain<=0:
				var damage:=clampi(roundi(5.0+.085*float(e.max_hp)),7,70)
				var loss:=mini(lives,damage);lives-=loss;king_damage_taken+=loss
				record_shrine_escape(str(e.type),int(e.lane),loss)
				remain=1.0;add_fx(point(e),Vector2(shrine),Color("#ff805f"),"legion_king_hit",.25,.45)
			king_enemy_cd[id]=remain
	else:
		king_regen_clock+=dt
		if king_regen_clock>=1.0:
			king_regen_clock-=1.0;lives=mini(max_lives,lives+int(king_upgrades.regen)*3)
	for id in king_enemy_cd.keys():
		if not near.has(id):king_enemy_cd.erase(id)
