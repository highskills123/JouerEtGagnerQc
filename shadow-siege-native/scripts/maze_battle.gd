class_name SiegeMazeBattle
extends SiegeBattle
## Original Maze TD custom-game foundation. Real tower purchases reshape
## the true enemy path only in preparation; no teleporting live monsters.
const EXTENT:=Vector2i(16,11)
const GATE:=Vector2i(0,5)
const SHRINE:=Vector2i(15,5)
var route_revision:int=0
var custom_recorded:bool=false
var longest_route:int=0
var maze_blocks:Dictionary={}
var maze_heroic:bool=false
func _init(catalog:Dictionary,hard:bool=false)->void:
	super(catalog.duplicate(true),0,"normal","akira")
	maze_heroic=hard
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
	if maze_heroic:
		map.name="Labyrinth Bastion • Heroic";map.waves=8;map.scale=1.65
		for p in [Vector2i(6,4),Vector2i(6,6),Vector2i(9,4),Vector2i(9,6)]:maze_blocks[p]=true
		map.waveQueues.append_array([
			["warden","hourglass","shield","scarab","healer","hound","riftduelist","armor","warden","leech","swift","tempest"],
			["scarab","warden","riftduelist","healer","hourglass","armor","shield","leech","hound","warden","archivist","scarab"],
			["armor","scarab","warden","healer","riftduelist","hound","hourglass","shield","leech","warden","sovereign","tempest"]])
	blocked_cells=maze_blocks.duplicate();alternate_path.clear()
	guardian_access={}
	for kind in SiegeRankedDuel.KIT:guardian_access[kind]=true
	guardian_capacity=32 if maze_heroic else 28;gold=1150 if maze_heroic else 900;lives=12 if maze_heroic else 15;max_lives=lives
	replace_route(SiegeMazePath.shortest(EXTENT,GATE,SHRINE,maze_blocks))
	hero_cell=Vector2(SHRINE);longest_route=path.size()
func board_extent()->Vector2i:return EXTENT
func move_hero(_cell:Vector2i)->bool:return false # shrine defender is fixed in Maze TD
func blocked_with(extra:Vector2i=Vector2i(-1,-1),omit:Vector2i=Vector2i(-1,-1))->Dictionary:
	var blocked:=maze_blocks.duplicate()
	for tower in towers:
		if tower.cell!=omit:blocked[tower.cell]=true
	if extra.x>=0:blocked[extra]=true
	return blocked
func candidate_route(cell:Vector2i)->Array[Vector2]:
	if phase!="build" or not Rect2i(Vector2i.ZERO,EXTENT).has_point(cell) or cell in [GATE,SHRINE] or maze_blocks.has(cell) or not tower_at(cell).is_empty() or Vector2(cell)==hero_cell:return []
	return SiegeMazePath.shortest(EXTENT,GATE,SHRINE,blocked_with(cell))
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
	var route:=SiegeMazePath.shortest(EXTENT,GATE,SHRINE,blocked_with(Vector2i(-1,-1),cell))
	if route.is_empty():return false
	var prior:Array[Vector2]=path.duplicate()
	replace_route(route)
	if not super(cell):replace_route(prior);return false
	route_revision+=1;changed.emit();return true
