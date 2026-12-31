class_name SiegeMazeBattle
extends SiegeBattle
## Original Maze TD custom-game foundation. Real tower purchases reshape
## the true enemy path only in preparation; no teleporting live monsters.
const EXTENT:=Vector2i(16,11)
const GATE:=Vector2i(0,5)
const SHRINE:=Vector2i(15,5)
const CATACOMBS_EXTENT:=Vector2i(10,18)
const CATACOMBS_GATE:=Vector2i(1,0)
const CATACOMBS_SHRINE:=Vector2i(8,17)
var maze_extent:Vector2i=EXTENT
var maze_gate:Vector2i=GATE
var maze_shrine:Vector2i=SHRINE
var maze_catacombs:bool=false
var route_revision:int=0
var custom_recorded:bool=false
var longest_route:int=0
var maze_blocks:Dictionary={}
var maze_heroic:bool=false
func _init(catalog:Dictionary,hard:bool=false,catacombs:bool=false)->void:
	super(catalog.duplicate(true),0,"normal","akira")
	maze_heroic=hard;maze_catacombs=catacombs
	map=map.duplicate(true);map.name="Labyrinth Bastion";map.waves=5;map.scale=1.25
	map.waveQueues=[
		["scout","swift","scout","armor","swift","healer"],
		["armor","shield","swift","hound","healer","scout","armor","warden"],
		["warden","armor","hourglass","shield","hound","healer","armor","scarab","swift"],
		["hound","warden","scarab","armor","hourglass","shield","leech","swift","armor","warden"],
		["warden","armor","scarab","healer","riftduelist","hound","sovereign","warden","armor"]
	]
	# Fixed low pillars remain obstacles; every other free tile, including
	# the current path, may be purchased while preserving a valid route.
	for p in [Vector2i(4,2),Vector2i(4,8),Vector2i(11,2),Vector2i(11,8)]:maze_blocks[p]=true
	if maze_heroic or maze_catacombs:
		map.name="Labyrinth Bastion • Heroic";map.waves=8;map.scale=1.65
		for p in [Vector2i(6,4),Vector2i(6,6),Vector2i(9,4),Vector2i(9,6)]:maze_blocks[p]=true
		map.waveQueues.append_array([
			["warden","hourglass","shield","scarab","healer","hound","riftduelist","armor","warden","leech","swift","tempest"],
			["scarab","warden","riftduelist","healer","hourglass","armor","shield","leech","hound","warden","archivist","scarab"],
			["armor","scarab","warden","healer","riftduelist","hound","hourglass","shield","leech","warden","sovereign","tempest"]])
	if maze_catacombs:
		# Three long offset stone walls require a genuinely winding portrait
		# route; legal player construction can further redirect the path.
		maze_extent=CATACOMBS_EXTENT;maze_gate=CATACOMBS_GATE;maze_shrine=CATACOMBS_SHRINE
		map.name="Verdant Catacombs • Heroic" if maze_heroic else "Verdant Catacombs"
		map.scale=1.70 if maze_heroic else 1.42
		maze_blocks.clear()
		for x in range(6):maze_blocks[Vector2i(x,4)]=true
		for x in range(4,10):maze_blocks[Vector2i(x,9)]=true
		for x in range(5):maze_blocks[Vector2i(x,13)]=true
		if maze_heroic:
			for p in [Vector2i(3,2),Vector2i(7,7),Vector2i(2,11),Vector2i(7,15)]:maze_blocks[p]=true
	blocked_cells=maze_blocks.duplicate();alternate_path.clear()
	guardian_access={}
	for kind in SiegeRankedDuel.KIT:guardian_access[kind]=true
	guardian_capacity=32 if maze_heroic else (30 if maze_catacombs else 28);gold=1150 if maze_heroic else (1050 if maze_catacombs else 900);lives=12 if maze_heroic else 15;max_lives=lives
	replace_route(SiegeMazePath.shortest(maze_extent,maze_gate,maze_shrine,maze_blocks))
	hero_cell=Vector2(maze_shrine);longest_route=path.size()
func board_extent()->Vector2i:return maze_extent
func record_key()->String:return ("maze:catacombs:heroic" if maze_heroic else "maze:catacombs:story") if maze_catacombs else ("maze:heroic" if maze_heroic else "maze")
## Actual authored queue for the next build phase, not a simulated score
## or a promise of a particular route outcome.
func next_wave_forecast()->Dictionary:
	if phase!="build" or wave<0 or wave>=int(map.waves):return {}
	var upcoming:Array=map.waveQueues[wave]
	var bosses:Array[String]=[]
	for kind in upcoming:
		if kind in SiegeBattle.BOSS_TYPES:bosses.append(str(data.enemies[kind].name))
	return {"wave":wave+1,"total":upcoming.size(),"bosses":bosses}
func move_hero(_cell:Vector2i)->bool:return false # shrine defender is fixed in Maze TD
func blocked_with(extra:Vector2i=Vector2i(-1,-1),omit:Vector2i=Vector2i(-1,-1))->Dictionary:
	var blocked:=maze_blocks.duplicate()
	for tower in towers:
		if tower.cell!=omit:blocked[tower.cell]=true
	if extra.x>=0:blocked[extra]=true
	return blocked
func candidate_route(cell:Vector2i)->Array[Vector2]:
	if phase!="build" or not Rect2i(Vector2i.ZERO,maze_extent).has_point(cell) or cell in [maze_gate,maze_shrine] or maze_blocks.has(cell) or not tower_at(cell).is_empty() or Vector2(cell)==hero_cell:return []
	return SiegeMazePath.shortest(maze_extent,maze_gate,maze_shrine,blocked_with(cell))
func replace_route(route:Array[Vector2])->void:
	path.assign(route);path_cells.clear();map.path=[]
	for at in path:path_cells[Vector2i(at)]=true;map.path.append([int(at.x),int(at.y)])
func place(cell:Vector2i,kind:String)->bool:
	if phase!="build" or towers.size()>=guardian_capacity or not guardian_available(kind) or gold<int(data.towers[kind].cost):return false
	var route:=candidate_route(cell)
	if route.is_empty():return false
	# The base purchase still enforces real prices, ownership of the tile,
	# capacity and catalogue; only the candidate path is changed before it.
	var prior:Array[Vector2]=path.duplicate()
	replace_route(route)
	if not super(cell,kind):replace_route(prior);return false
	route_revision+=1;longest_route=maxi(longest_route,path.size());changed.emit()
	return true
func sell(cell:Vector2i)->bool:
	if phase!="build" or tower_at(cell).is_empty():return false
	var route:=SiegeMazePath.shortest(maze_extent,maze_gate,maze_shrine,blocked_with(Vector2i(-1,-1),cell))
	if route.is_empty():return false
	var prior:Array[Vector2]=path.duplicate()
	replace_route(route)
	if not super(cell):replace_route(prior);return false
	route_revision+=1;changed.emit();return true
