class_name SiegeCrossroadsBattle
extends SiegeTimedGuardianBattle
## Switchback Siege: a real single queue rerouted at a junction between
## waves. Both mirrored corridors remain reserved, so a switch cannot
## strand or teleport monsters or invalidate existing paid guardians.
const EXTENT:=Vector2i(17,13)
const GATE:=Vector2i(0,6)
const SHRINE:=Vector2i(16,6)
const MAX_CHARGES:=2
const HEROIC_NORTH_RUSH:Array[Vector2i]=[Vector2i(5,2),Vector2i(6,2),Vector2i(7,2),Vector2i(8,2)]
const HEROIC_RUSH_FACTOR:float=1.22
const HEROIC_WARD_FRACTION:float=.15
var corridors:Array=[]
var selected_route:int=0
var switch_charges:int=1
var switches_used:int=0
var switched_this_wave:bool=false
var heroic:bool=false
var custom_recorded:bool=false
var launched_routes:Array[int]=[]
func _init(catalog:Dictionary,hard:bool=false)->void:
	super(catalog.duplicate(true),0,"normal","akira")
	heroic=hard;map=map.duplicate(true);map.name="Switchback Siege";map.waves=8;map.scale=1.50 if hard else 1.12
	map.waveQueues=[
		["scout","swift","armor","scout","swift","healer"],
		["armor","shield","hound","warden","swift","healer","armor"],
		["warden","scarab","armor","hourglass","hound","shield","swift","healer"],
		["warden","armor","shield","hound","leech","swift","scarab","tempest"],
		["scarab","riftduelist","armor","healer","hourglass","warden","shield","hound","swift"],
		["warden","armor","riftduelist","hourglass","leech","shield","scarab","archivist"],
		["warden","scarab","armor","hound","leech","riftduelist","healer","hourglass","tempest"],
		["scarab","warden","riftduelist","armor","healer","hourglass","leech","archivist","sovereign"]
	]
	if heroic:
		for q in map.waveQueues:q.append_array(["armor","hound"])
	difficulty=difficulty.duplicate(true);difficulty.speed=1.18 if hard else 1.0
	corridors=[route_for(0),route_for(1)]
	path_cells.clear();alternate_path.clear();blocked_cells.clear();path_speed_cells.clear()
	if heroic:
		for tile in HEROIC_NORTH_RUSH:path_speed_cells[tile]=HEROIC_RUSH_FACTOR
	for route in corridors:
		for p in route:path_cells[p]=true
	for cell in [Vector2i(1,2),Vector2i(1,10),Vector2i(15,2),Vector2i(15,10)]:blocked_cells[cell]=true
	guardian_access={}
	for kind in SiegeRankedDuel.KIT:guardian_access[kind]=true
	gold=900;guardian_capacity=24 if hard else 30;lives=12 if hard else 16;max_lives=lives;hero_cell=Vector2(SHRINE);install_route(0)
static func route_for(side:int)->Array[Vector2i]:
	var result:Array[Vector2i]=[]
	var row:=2 if side==0 else 10
	var direction:=-1 if side==0 else 1
	for x in range(4):result.append(Vector2i(x,6))
	for y in range(6+direction,row+direction,direction):result.append(Vector2i(3,y))
	for x in range(4,13):result.append(Vector2i(x,row))
	for y in range(row-direction,6-direction,-direction):result.append(Vector2i(12,y))
	for x in range(13,17):result.append(Vector2i(x,6))
	return result
func board_extent()->Vector2i:return EXTENT
func record_key()->String:return "crossroads:heroic" if heroic else "crossroads:story"
func charge_cap()->int:return 1 if heroic else MAX_CHARGES
func recharge_interval()->int:return 3 if heroic else 2
func branch_rule(side:int)->String:
	if not heroic:return "Standard road"
	return "Rush stones +22% movement" if side==0 else "Enemies gain a ward equal to 15% max HP"
func spawn(kind:String,lane:int=-1)->void:
	super(kind,lane)
	if heroic and selected_route==1 and not enemies.is_empty():
		var e:Dictionary=enemies[-1];var bonus:=float(e.max_hp)*HEROIC_WARD_FRACTION
		e.shield=float(e.shield)+bonus;e.max_shield=float(e.max_shield)+bonus
		if OS.is_debug_build() and OS.has_feature("android"):
			print("SS_NATIVE_CROSSROADS_WARD_SPAWN ",wave," ",kind," ",int(e.id)," ",roundi(bonus/float(e.max_hp)*1000))
func move_hero(_cell:Vector2i)->bool:return false
func place(cell:Vector2i,kind:String)->bool:return phase=="build" and super(cell,kind)
func install_route(side:int)->void:
	selected_route=side;path.clear();map.path=[]
	for cell in corridors[side]:path.append(Vector2(cell));map.path.append([cell.x,cell.y])
func switch_route()->bool:
	if phase!="build" or wave>=int(map.waves) or switched_this_wave or switch_charges<=0 or not enemies.is_empty():return false
	switch_charges-=1;switches_used+=1;switched_this_wave=true;install_route(1-selected_route);changed.emit();return true
## Shared deterministic recommendation uses both real route corridors and
## the selected guardian's true base range. It never purchases anything.
func recommended_cell(kind:String)->Vector2i:
	if phase!="build" or not guardian_available(kind) or gold<int(data.towers[kind].cost) or towers.size()>=guardian_capacity:return Vector2i(-1,-1)
	var at:=Vector2i(-1,-1);var high:float=-1;var reach:=float(data.towers[kind].range)
	for y in range(EXTENT.y):
		for x in range(EXTENT.x):
			var p:=Vector2i(x,y)
			if path_cells.has(p) or blocked_cells.has(p) or not tower_at(p).is_empty():continue
			var score:float=0
			for route in corridors:
				for v in route:
					if Vector2(p).distance_to(Vector2(v))<=reach:score+=1
			if score>high:at=p;high=score
	return at
func route_forecast()->Dictionary:
	if phase!="build" or wave>=int(map.waves):return {}
	var q:Array=map.waveQueues[wave];var bosses:Array[String]=[]
	for kind in q:
		if kind in BOSS_TYPES:bosses.append(str(data.enemies[kind].name))
	return {"wave":wave+1,"side":selected_route,"charges":switch_charges,"switch_available":switch_charges>0 and not switched_this_wave,"foes":q.size(),"bosses":bosses,"rule":branch_rule(selected_route)}
func begin_wave()->bool:
	if not super():return false
	launched_routes.append(selected_route)
	return true
func step(dt:float)->void:
	var previous:=phase
	super(dt)
	if previous=="wave" and phase=="build":
		# Default gate switches every preparation. Earn one scarce reroute
		# charge per two cleared waves; never grant one for a lost match.
		switched_this_wave=false
		if wave%recharge_interval()==0:switch_charges=mini(charge_cap(),switch_charges+1)
		install_route(wave%2);changed.emit()
