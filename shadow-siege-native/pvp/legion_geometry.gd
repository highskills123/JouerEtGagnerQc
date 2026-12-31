class_name SiegeLegionGeometry
extends RefCounted
## Four truly disjoint 13×13 construction squares per team. Each square
## has its own gate, measured road and private pad list. The two team
## boards are identical; the right is mirrored ONLY in the overview.
const EXTENT:=Vector2i(27,36)
const CONVERGENCE:=Vector2i(13,13)
const SHRINE:=Vector2i(13,34)
const SOLO_EXTENT:=Vector2i(13,23)
const SOLO_SHRINE:=Vector2i(6,21)
const SECTOR_SIDE:int=13
const CAMP_GAP:int=3
const COMBINED_EXTENT:=Vector2i(EXTENT.x*2+CAMP_GAP,EXTENT.y)
const ORIGINS:Array[Vector2i]=[Vector2i(0,0),Vector2i(14,0),Vector2i(14,14),Vector2i(0,14)]
static func sector(seat:int)->Rect2i:
	return Rect2i(ORIGINS[seat],Vector2i.ONE*SECTOR_SIDE) if seat in range(4) else Rect2i()
static func owner_at(cell:Vector2i)->int:
	for seat in range(4):
		if sector(seat).has_point(cell):return seat
	return -1
static func rotate_cell(p:Vector2i,seat:int)->Vector2i:
	var delta:=p-CONVERGENCE
	for i in range(seat):delta=Vector2i(-delta.y,delta.x)
	return CONVERGENCE+delta
static func routes()->Array[Array]:
	var base:Array[Vector2]=[]
	var keys:Array[Vector2i]=[Vector2i(0,2),Vector2i(10,2),Vector2i(10,5),Vector2i(3,5),Vector2i(3,8),Vector2i(11,8),Vector2i(11,12),Vector2i(13,12),CONVERGENCE]
	base.append(Vector2(keys[0]))
	for i in range(1,keys.size()):
		var p:=keys[i-1];var target:=keys[i];var step:=Vector2i(signi(target.x-p.x),signi(target.y-p.y))
		while p!=target:p+=step;base.append(Vector2(p))
	var result:Array[Array]=[]
	for seat in range(4):
		var route:Array[Vector2]=[]
		for cell in base:route.append(Vector2(rotate_cell(Vector2i(cell),seat)))
		# Every seat actually joins the same corridor from convergence to King.
		for y in range(CONVERGENCE.y+1,SHRINE.y+1):route.append(Vector2(SHRINE.x,y))
		result.append(route)
	return result
static func pads(seat:int)->Array[Vector2i]:
	var result:Array[Vector2i]=[]
	if seat not in range(4):return result
	var road:=routes()[0]
	for y in range(1,12):
		for x in range(1,12):
			var cell:=Vector2i(x,y)
			if Vector2(cell) not in road:result.append(rotate_cell(cell,seat))
	return result
static func pad_home(seat:int,cell:Vector2i,road:Array)->int:
	if owner_at(cell)!=seat:return -1
	var index:=-1;var best:=INF
	for i in range(4,road.size()-2):
		if owner_at(Vector2i(road[i]))!=seat:continue
		var distance:=Vector2(cell).distance_squared_to(road[i])
		if distance<best:best=distance;index=i
	return index
static func overview_cell(team:int,cell:Vector2)->Vector2:
	return cell if team==0 else Vector2(float(COMBINED_EXTENT.x-1)-cell.x,cell.y)

## Independent authentic duel: one full construction square per side,
## one owned lane, same width as a camp sector, dedicated King corridor.
static func duel_route()->Array[Vector2]:
	var keys:Array[Vector2i]=[Vector2i(0,2),Vector2i(10,2),Vector2i(10,5),Vector2i(3,5),Vector2i(3,8),Vector2i(11,8),Vector2i(11,12),Vector2i(6,12),SOLO_SHRINE]
	var result:Array[Vector2]=[Vector2(keys[0])]
	for i in range(1,keys.size()):
		var p:=keys[i-1];var target:=keys[i];var step:=Vector2i(signi(target.x-p.x),signi(target.y-p.y))
		while p!=target:p+=step;result.append(Vector2(p))
	return result
static func duel_pads()->Array[Vector2i]:
	var result:Array[Vector2i]=[];var route:=duel_route()
	for y in range(1,12):
		for x in range(1,12):
			var p:=Vector2i(x,y)
			if Vector2(p) not in route:result.append(p)
	return result
