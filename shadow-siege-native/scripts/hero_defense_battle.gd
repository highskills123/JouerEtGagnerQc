class_name SiegeHeroDefenseBattle
extends SiegeBattle
## Hero-centric standalone custom-mode core. Equipment and XP belong to
## this run only, never change the catalogue/campaign or paid cosmetics.
const EQUIPMENT:Array[String]=["edge","focus","stride"]
const MAX_TIER:int=3
const BASE_COSTS:Dictionary={"edge":85,"focus":95,"stride":75}
var base_hero:Dictionary={}
var equipment:Dictionary={"edge":0,"focus":0,"stride":0}
var earned_xp:int=0
var hero_level:int=1
var spell_casts:int=0
func _init(catalog:Dictionary,chosen:String="akira")->void:
	super(catalog.duplicate(true),0,"normal",chosen)
	map=map.duplicate(true);map.name="Hero Defense • Echo Gate";map.waves=5;map.scale=.9
	map.waveQueues=[
		["scout","swift","scout","armor","swift"],
		["armor","swift","shield","healer","hound","scout"],
		["armor","hound","shield","warden","swift","healer"],
		["warden","armor","hound","scarab","swift","shield","scout"],
		["warden","armor","healer","hound","sovereign","swift"]
	]
	guardian_capacity=0;gold=220;max_lives=12;lives=max_lives
	base_hero=hero.duplicate(true);rebuild_hero()
func rebuild_hero()->void:
	hero=base_hero.duplicate(true)
	hero.damage=float(base_hero.damage)*(1.50+.16*float(hero_level-1)+.28*float(equipment.edge))
	hero.range=float(base_hero.range)+.35+.20*float(equipment.stride)
	hero.interval=float(base_hero.interval)*.85*pow(.90,int(equipment.stride))
	hero.skillDamage=float(base_hero.skillDamage)*(1.25+.12*float(hero_level-1)+.22*float(equipment.focus))
	hero.cooldown=maxf(4.0,float(base_hero.cooldown)*.50*pow(.86,int(equipment.focus)))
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
	var level:=1+floori(float(earned_xp)/50.0)
	if level!=hero_level:hero_level=level;rebuild_hero();changed.emit()
