class_name SiegeSharedBoard
extends SiegeBattle
## Isolated authoritative team-board foundation. One actual enemy list,
## one shrine, one continuous grid, one set of tower attacks. Not yet
## part of ranked matchmaking or an exposed Android mode.
const STARTING_GOLD:int=720
const PLAYER_TOWER_CAP:int=12
var team_size:int
var extent:Vector2i
var shrine:Vector2i
var routes:Array[Array]=[]
var seat_gold:Array[int]=[]
var owner_by_tower:Dictionary={}
func _init(catalog:Dictionary,size:int)->void:
	super(catalog.duplicate(true),0,"normal","akira")
	assert(size in [2,4])
	team_size=size;extent=Vector2i(17,13) if size==2 else Vector2i(21,21)
	shrine=Vector2i((extent-Vector2i.ONE)/2)
	map=map.duplicate(true);map.name="Convergence Citadel";map.waves=3;map.scale=1.60
	map.waveQueues=[[],[],[]]
	for i in range(size):
		map.waveQueues[0].append_array(["scout","swift","armor","healer"])
		map.waveQueues[1].append_array(["armor","hound","shield","warden"])
		map.waveQueues[2].append_array(["warden","scarab","armor","healer"])
	map.waveQueues[2].append("sovereign")
	path.clear();path_cells.clear();alternate_path.clear();blocked_cells.clear()
	var west:Array[Vector2]=[]
	var bend:=shrine.x-3
	for x in range(4):west.append(Vector2(x,shrine.y))
	for y in range(shrine.y-1,shrine.y-3,-1):west.append(Vector2(3,y))
	for x in range(4,bend+1):west.append(Vector2(x,shrine.y-2))
	for y in range(shrine.y-1,shrine.y+1):west.append(Vector2(bend,y))
	for x in range(bend+1,shrine.x+1):west.append(Vector2(x,shrine.y))
	for seat in range(size):
		var route:Array[Vector2]=[]
		for at in west:
			var delta:=Vector2i(at)-shrine
			var rotated:=delta
			if size==2 and seat==1:rotated=Vector2i(-delta.x,-delta.y)
			elif size==4:
				for turn in range(seat):rotated=Vector2i(-rotated.y,rotated.x)
			var cell:=shrine+rotated
			route.append(Vector2(cell));path_cells[cell]=true
		routes.append(route)
		seat_gold.append(STARTING_GOLD)
	path.assign(routes[0])
	map.path=[]
	for cell in path:map.path.append([int(cell.x),int(cell.y)])
	hero_cell=Vector2(shrine)
	gold=0;max_lives=size*10;lives=max_lives
	shrine_loss_by_gate.clear();shrine_loss_by_gate.resize(size);shrine_loss_by_gate.fill(0)
	guardian_capacity=size*PLAYER_TOWER_CAP
	guardian_access={}
	for kind in SiegeRankedDuel.KIT:guardian_access[kind]=true
func board_extent()->Vector2i:return extent
func enemy_route(e:Dictionary)->Array[Vector2]:
	var route:Array[Vector2]=routes[clampi(int(e.get("lane",0)),0,team_size-1)]
	return route
func planned_lane(index:int,number:int)->int:return (index+number-1)%team_size
func active_lane_counts()->Array[int]:
	var counts:Array[int]=[];counts.resize(team_size);counts.fill(0)
	for e in enemies:
		if e.hp>0:counts[int(e.lane)]+=1
	return counts
func lane_counts_for_span(first:int,count:int,number:int)->Array[int]:
	var counts:Array[int]=[];counts.resize(team_size);counts.fill(0)
	for i in range(maxi(0,count)):counts[planned_lane(first+i,number)]+=1
	return counts
func upcoming_lane_counts()->Array[int]:
	if phase=="build" and wave<int(map.waves):return lane_counts_for_span(0,map.waveQueues[wave].size(),wave+1)
	if phase=="wave":return lane_counts_for_span(wave_spawn_index,queue.size(),wave)
	return lane_counts_for_span(0,0,wave)
func record_shrine_escape(kind:String,lane:int,actual_loss:int)->void:
	if actual_loss<=0:return
	shrine_loss_by_enemy[kind]=int(shrine_loss_by_enemy.get(kind,0))+actual_loss
	shrine_loss_by_gate[clampi(lane,0,team_size-1)]+=actual_loss
func valid_seat(seat:int)->bool:return seat>=0 and seat<team_size
static func sector_at(cell:Vector2i,center:Vector2i,size:int)->int:
	var d:=cell-center
	if maxi(absi(d.x),absi(d.y))<=3:return -1 # shared central plaza
	if size==2:return 0 if d.x<0 else 1
	if absi(d.x)==absi(d.y):return -1 # shared sector boundary
	if absi(d.x)>absi(d.y):return 0 if d.x<0 else 2
	return 1 if d.y<0 else 3
func sector_for(cell:Vector2i)->int:return sector_at(cell,shrine,team_size)
func can_build_for(seat:int,cell:Vector2i)->bool:
	return valid_seat(seat) and Rect2i(Vector2i.ZERO,extent).has_point(cell) and (sector_for(cell)==seat or sector_for(cell)<0) and not path_cells.has(cell)
func owned_count(seat:int)->int:
	var count:=0
	for owner in owner_by_tower.values():
		if owner==seat:count+=1
	return count
func owns(seat:int,cell:Vector2i)->bool:
	var t:=tower_at(cell)
	return valid_seat(seat) and not t.is_empty() and int(owner_by_tower.get(int(t.id),-1))==seat
func place_for(seat:int,cell:Vector2i,kind:String)->bool:
	if not can_build_for(seat,cell) or owned_count(seat)>=PLAYER_TOWER_CAP:return false
	gold=seat_gold[seat]
	var placed:=place(cell,kind)
	seat_gold[seat]=gold;gold=0
	if placed:owner_by_tower[int(tower_at(cell).id)]=seat
	return placed
func upgrade_for(seat:int,cell:Vector2i)->bool:
	if not owns(seat,cell):return false
	gold=seat_gold[seat];var ok:=upgrade(cell);seat_gold[seat]=gold;gold=0
	return ok
func sell_for(seat:int,cell:Vector2i)->bool:
	if not owns(seat,cell):return false
	var id:=int(tower_at(cell).id)
	gold=seat_gold[seat];var ok:=sell(cell);seat_gold[seat]=gold;gold=0
	if ok:owner_by_tower.erase(id)
	return ok
func priority_for(seat:int,cell:Vector2i,priority:String)->bool:
	return owns(seat,cell) and set_priority(cell,priority)
var team_reward_remainder:int=0
func step(dt:float)->void:
	super(dt)
	# All genuine shared kills/wave clears pay the same amount to every
	# teammate. Keep indivisible remainder in the team pot, never invent RP.
	team_reward_remainder+=gold;gold=0
	var share:=floori(float(team_reward_remainder)/float(team_size))
	if share<=0:return
	for seat in range(team_size):seat_gold[seat]+=share
	team_reward_remainder-=share*team_size
