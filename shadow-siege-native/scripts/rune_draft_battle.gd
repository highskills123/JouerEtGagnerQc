class_name SiegeRuneDraftBattle
extends SiegeTimedGuardianBattle
## Original eight-wave custom challenge. Each preparation presents three
## real guardians, one chosen for this run only; no purchased randomness,
## no account/cosmetic unlocks, no ranked or campaign mutation.
const EXTENT:=Vector2i(16,10)
const POOL:Array[String]=["frost","flame","thunder","nova","bell","prism","glacier","tide","quill","exorcist","etcher","gale","sun","moon","warder","weaver","dial"]
var seed_value:int
var drafted:Array[String]=[]
var offers:Array[String]=[]
var chosen_this_wave:String=""
var heroic:bool=false
var custom_recorded:bool=false
var daily_recorded:bool=false
func _init(catalog:Dictionary,seed_id:int=1,hard:bool=false)->void:
	super(catalog.duplicate(true),0,"normal","akira")
	seed_value=clampi(seed_id,1,2147483646);heroic=hard
	map=map.duplicate(true);map.name="Runeforge Draft";map.waves=8;map.scale=2.0 if hard else 1.05
	difficulty=difficulty.duplicate(true);difficulty.speed=1.25 if hard else 1.0
	map.waveQueues=[
		["scout","swift","armor","scout","swift","healer"],
		["armor","hound","shield","swift","warden","healer","scout","armor"],
		["warden","armor","hound","scarab","swift","shield","healer","hourglass","armor"],
		["armor","warden","hourglass","hound","shield","healer","scarab","swift","tempest"],
		["warden","hound","armor","healer","leech","scarab","shield","riftduelist","swift","armor"],
		["riftduelist","warden","leech","hourglass","scarab","hound","shield","healer","archivist"],
		["warden","riftduelist","hound","scarab","hourglass","armor","healer","leech","shield","tempest"],
		["warden","riftduelist","scarab","healer","hound","hourglass","leech","archivist","sovereign"]
	]
	if hard:
		for q in map.waveQueues:q.append_array(["armor","hound"])
	var cells:=draft_route()
	path.clear();path_cells.clear();map.path=[];alternate_path.clear()
	for p in cells:path.append(Vector2(p));path_cells[p]=true;map.path.append([p.x,p.y])
	hero_cell=path[-1];guardian_access={"blade":true,"spirit":true}
	guardian_capacity=20 if hard else 28;lives=10 if hard else 15;max_lives=lives;gold=520
	refresh_offers()
static func draft_route()->Array[Vector2i]:
	var cells:Array[Vector2i]=[]
	for x in range(5):cells.append(Vector2i(x,4))
	for y in range(5,8):cells.append(Vector2i(4,y))
	for x in range(5,9):cells.append(Vector2i(x,7))
	for y in range(6,1,-1):cells.append(Vector2i(8,y))
	for x in range(9,13):cells.append(Vector2i(x,2))
	for y in range(3,6):cells.append(Vector2i(12,y))
	for x in range(13,16):cells.append(Vector2i(x,5))
	return cells
func board_extent()->Vector2i:return EXTENT
func move_hero(_cell:Vector2i)->bool:return false
func place(cell:Vector2i,kind:String)->bool:
	return phase=="build" and super(cell,kind)
func refresh_offers()->void:
	offers.clear();chosen_this_wave=""
	if phase!="build" or wave>=int(map.waves):return
	var remaining:Array[String]=[]
	for id in POOL:
		if data.towers.has(id) and not guardian_access.has(id):remaining.append(id)
	var rng:=RandomNumberGenerator.new();rng.seed=seed_value*104729+(wave+1)*8191
	for i in range(mini(3,remaining.size())):
		var chosen:=rng.randi_range(0,remaining.size()-1);offers.append(remaining[chosen]);remaining.remove_at(chosen)
func choose_guardian(id:String)->bool:
	if phase!="build" or not chosen_this_wave.is_empty() or id not in offers or guardian_access.has(id):return false
	guardian_access[id]=true;drafted.append(id);chosen_this_wave=id;changed.emit();return true
## Authored queue before a draft choice; the forecast is read-only and
## includes special enemies that the map variant actually substituted.
func next_wave_forecast()->Dictionary:
	if phase!="build" or wave<0 or wave>=int(map.waves):return {}
	var upcoming:Array=map.waveQueues[wave]
	var bosses:Array[String]=[]
	var threats:Array[String]=[]
	for kind in upcoming:
		if kind in SiegeBattle.BOSS_TYPES:bosses.append(str(data.enemies[kind].name))
		elif kind=="spireguard":threats.append(str(data.enemies[kind].name))
	return {"wave":wave+1,"total":upcoming.size(),"bosses":bosses,"threats":threats}
func begin_wave()->bool:
	if chosen_this_wave.is_empty():return false
	return super()
func step(dt:float)->void:
	var previous:=phase
	super(dt)
	if previous=="wave" and phase!="wave":
		if phase=="build":refresh_offers();changed.emit()

