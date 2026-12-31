class_name SiegeLegionBoard
extends SiegeVanguardBoard
## New ruleset: warriors are purchased on actual pads inside each owned
## construction square and rally to their corresponding lane on combat.
## Draft eligibility and costs are validated by the authoritative board.
var draft_policy:String=SiegeLegionDraft.FREE
var draft_seed:int=0
var owned_pads:Array[Array]=[]
var home_indices:Array[Array]=[]
func _init(catalog:Dictionary,policy:String,seed_value:int)->void:
	super(catalog,4,"classic",true)
	assert(SiegeLegionDraft.valid_policy(policy))
	draft_policy=policy;draft_seed=seed_value
	extent=SiegeLegionGeometry.EXTENT;shrine=SiegeLegionGeometry.SHRINE
	map.name="Legion Camps";routes=SiegeLegionGeometry.routes();path.clear();path_cells.clear();path_speed_cells.clear()
	for road in routes:
		for cell in road:path_cells[Vector2i(cell)]=true
	path.assign(routes[0]);map.path=[]
	for cell in path:map.path.append([int(cell.x),int(cell.y)])
	for seat in range(4):
		var pads:Array[Vector2i]=SiegeLegionGeometry.pads(seat)
		var homes:Array[int]=[]
		for cell in pads:
			assert(SiegeLegionGeometry.owner_at(cell)==seat and not path_cells.has(cell))
			homes.append(SiegeLegionGeometry.pad_home(seat,cell,routes[seat]))
		owned_pads.append(pads);home_indices.append(homes)
func choices_for(seat:int)->Array[String]:
	return SiegeLegionDraft.choices(draft_policy,draft_seed,mini(WAVES,wave+1),seat)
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
	return super(f)
