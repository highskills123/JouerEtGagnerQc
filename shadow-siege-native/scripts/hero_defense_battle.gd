class_name SiegeHeroDefenseBattle
extends SiegeBattle
## Hero-centric standalone custom-mode core. Equipment and XP belong to
## this run only, never change the catalogue/campaign or paid cosmetics.
const ARENA_EXTENT:=Vector2i(14,9)
const EQUIPMENT:Array[String]=["edge","focus","stride"]
const MAX_TIER:int=3
const XP_PER_LEVEL:int=50
const BASE_COSTS:Dictionary={"edge":85,"focus":95,"stride":75}
var base_hero:Dictionary={}
var equipment:Dictionary={"edge":0,"focus":0,"stride":0}
var earned_xp:int=0
var custom_recorded:bool=false
var hero_level:int=1
var spell_casts:int=0
var heroic:bool=false
func _init(catalog:Dictionary,chosen:String="akira",hard:bool=false)->void:
	super(catalog.duplicate(true),0,"normal",chosen)
	map=map.duplicate(true);heroic=hard;map.name="Hero Defense • Echo Gate";map.waves=5;map.scale=1.35 if heroic else .9
	map.waveQueues=[
		["scout","swift","scout","armor","swift"],
		["armor","swift","shield","healer","hound","scout"],
		["armor","hound","shield","warden","swift","healer"],
		["warden","armor","hound","scarab","swift","shield","scout"],
		["warden","armor","healer","hound","sovereign","swift"]
	]
	if heroic:
		for i in range(map.waveQueues.size()):
			map.waveQueues[i].append_array(["armor","hound"] if i<4 else ["warden","sovereign"])
	# Real continuous larger route, separate from the ordinary story map.
	path.clear();path_cells.clear();alternate_path.clear();map.path=[]
	var points:=echo_route()
	for cell in points:path.append(Vector2(cell));path_cells[cell]=true;map.path.append([cell.x,cell.y])
	hero_cell=path[2]
	guardian_capacity=0;gold=220;max_lives=8 if heroic else 12;lives=max_lives
	base_hero=hero.duplicate(true);rebuild_hero()
static func echo_route()->Array[Vector2i]:
	var points:Array[Vector2i]=[]
	for x in range(4):points.append(Vector2i(x,4))
	for y in range(5,7):points.append(Vector2i(3,y))
	for x in range(4,7):points.append(Vector2i(x,6))
	for y in range(5,1,-1):points.append(Vector2i(6,y))
	for x in range(7,11):points.append(Vector2i(x,2))
	for y in range(3,5):points.append(Vector2i(10,y))
	for x in range(11,14):points.append(Vector2i(x,4))
	return points
func board_extent()->Vector2i:return ARENA_EXTENT
func hero_with_equipment(gear:Dictionary)->Dictionary:
	var result:=base_hero.duplicate(true)
	result.damage=float(base_hero.damage)*(1.50+.16*float(hero_level-1)+.28*float(gear.edge))
	result.range=float(base_hero.range)+.35+.20*float(gear.stride)
	result.interval=float(base_hero.interval)*.85*pow(.90,int(gear.stride))
	result.skillDamage=float(base_hero.skillDamage)*(1.25+.12*float(hero_level-1)+.22*float(gear.focus))
	result.cooldown=maxf(4.0,float(base_hero.cooldown)*.50*pow(.86,int(gear.focus)))
	return result
func rebuild_hero()->void:hero=hero_with_equipment(equipment)
## Exact run-local next tier using the same stats function as a paid upgrade.
## No gold, gear, level or hero mutation before explicit purchase.
func equipment_preview(kind:String)->Dictionary:
	var price:=equipment_price(kind)
	if price<0:return {}
	var next:=equipment.duplicate();next[kind]=int(next[kind])+1
	return {"tier":int(next[kind]),"price":price,"before":hero_with_equipment(equipment),"after":hero_with_equipment(next)}
func equipment_price(kind:String)->int:
	if kind not in EQUIPMENT or int(equipment[kind])>=MAX_TIER:return -1
	return int(BASE_COSTS[kind])*(int(equipment[kind])+1)
func equip(kind:String)->bool:
	var price:=equipment_price(kind)
	if phase!="build" or price<0 or gold<price:return false
	gold-=price;equipment[kind]=int(equipment[kind])+1;rebuild_hero();changed.emit();return true
func cast(cell:Vector2i)->bool:
	var result:=super(cell)
	if result:spell_casts+=1
	return result
func step(dt:float)->void:
	var prior:=kills
	super(dt)
	# Only kills credited by the actual battle produce experience. Leaks
	# do not count, and preview/invalid actions cannot level the hero.
	var gained:=maxi(0,kills-prior)
	if gained<=0:return
	earned_xp+=gained*10
	var level:=1+floori(float(earned_xp)/float(XP_PER_LEVEL))
	if level!=hero_level:hero_level=level;rebuild_hero();changed.emit()
