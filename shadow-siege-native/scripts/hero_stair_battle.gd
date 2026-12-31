class_name SiegeHeroStairBattle
extends SiegeHeroDefenseBattle
## Second solo Hero Defense arena designed for portrait phones. The
## actual winding road, focus wells and rush stones change positioning,
## not merely the painted background. Original Echo Gate is untouched.
const STAIR_EXTENT:=Vector2i(10,17)
const FOCUS_WELLS:Array[Vector2i]=[Vector2i(5,3),Vector2i(4,10),Vector2i(4,16)]
const RUSH_STONES:Array[Vector2i]=[Vector2i(8,5),Vector2i(2,8),Vector2i(7,12)]
const WELL_RECOVERY:float=1.20
const RUSH_FACTOR:float=1.18
func _init(catalog:Dictionary,chosen:String="akira",hard:bool=false)->void:
	super(catalog,chosen,hard)
	map=map.duplicate(true);map.name="Hero Defense • Tempest Stair";map.waves=8;map.scale=1.65 if heroic else 1.12
	map.waveQueues=[
		["scout","swift","armor","scout","swift","healer"],
		["armor","swift","shield","healer","hound","scout","armor"],
		["armor","hound","shield","warden","swift","healer","scarab"],
		["warden","armor","hound","scarab","swift","shield","tempest"],
		["warden","scarab","hourglass","armor","swift","healer","hound","leech"],
		["hourglass","warden","leech","shield","scarab","armor","hound","archivist"],
		["riftduelist","warden","healer","hourglass","hound","scarab","armor","tempest"],
		["warden","armor","healer","riftduelist","hourglass","leech","archivist","sovereign"]
	]
	if heroic:
		for q in map.waveQueues:q.append_array(["armor","hound"])
	difficulty=difficulty.duplicate(true);difficulty.speed=1.16 if heroic else 1.0
	path.clear();path_cells.clear();alternate_path.clear();map.path=[];path_speed_cells.clear()
	for p in stair_route():path.append(Vector2(p));path_cells[p]=true;map.path.append([p.x,p.y])
	for p in RUSH_STONES:path_speed_cells[p]=RUSH_FACTOR
	hero_cell=path[2];guardian_capacity=0;gold=250;lives=12 if heroic else 16;max_lives=lives
static func stair_route()->Array[Vector2i]:
	var p:Array[Vector2i]=[]
	for y in range(4):p.append(Vector2i(1,y))
	for x in range(2,9):p.append(Vector2i(x,3))
	for y in range(4,7):p.append(Vector2i(8,y))
	for x in range(7,1,-1):p.append(Vector2i(x,6))
	for y in range(7,11):p.append(Vector2i(2,y))
	for x in range(3,8):p.append(Vector2i(x,10))
	for y in range(11,14):p.append(Vector2i(7,y))
	for x in range(6,0,-1):p.append(Vector2i(x,13))
	for y in range(14,17):p.append(Vector2i(1,y))
	for x in range(2,9):p.append(Vector2i(x,16))
	return p
func board_extent()->Vector2i:return STAIR_EXTENT
func on_focus_well()->bool:return Vector2i(hero_cell) in FOCUS_WELLS
func hero_skill_recovery()->float:
	var base:=super()
	return base*WELL_RECOVERY if on_focus_well() else base
func record_key()->String:return "hero:stair:%s:%s"%["heroic" if heroic else "story",hero_id]
