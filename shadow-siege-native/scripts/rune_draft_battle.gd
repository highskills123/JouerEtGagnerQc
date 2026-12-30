class_name SiegeRuneDraftBattle
extends SiegeBattle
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
const CAST_WINDUP:float=.22
const CAST_DURATION:float=.55
var draft_casts:Dictionary={}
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
	var cells:Array[Vector2i]=[]
	for x in range(5):cells.append(Vector2i(x,4))
	for y in range(5,8):cells.append(Vector2i(4,y))
	for x in range(5,9):cells.append(Vector2i(x,7))
	for y in range(6,1,-1):cells.append(Vector2i(8,y))
	for x in range(9,13):cells.append(Vector2i(x,2))
	for y in range(3,6):cells.append(Vector2i(12,y))
	for x in range(13,16):cells.append(Vector2i(x,5))
	path.clear();path_cells.clear();map.path=[];alternate_path.clear()
	for p in cells:path.append(Vector2(p));path_cells[p]=true;map.path.append([p.x,p.y])
	hero_cell=path[-1];guardian_access={"blade":true,"spirit":true}
	guardian_capacity=20 if hard else 28;lives=10 if hard else 15;max_lives=lives;gold=520
	refresh_offers()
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
func begin_wave()->bool:
	if chosen_this_wave.is_empty():return false
	return super()
func step(dt:float)->void:
	var previous:=phase
	super(dt)
	if previous=="wave" and phase!="wave":
		draft_casts.clear()
		if phase=="build":refresh_offers();changed.emit()

func start_custom_guardian_cast(t:Dictionary,e:Dictionary,damage:float)->bool:
	if t.type not in ["nova","gale","bell","moon","sun","warder","weaver","dial"]:return false
	if draft_casts.has(int(t.id)):return true
	var windup:=float(data.towers.bell.echoDelay) if t.type=="bell" else CAST_WINDUP
	draft_casts[int(t.id)]={"windup":windup,"duration":windup+.33,"kind":str(t.type),"source":Vector2(t.cell),"target":point(e),"enemy":int(e.id),"elapsed":0.0,"damage":damage,"impact":false,"contact":false}
	return true
func advance_custom_guardian_casts(dt:float)->void:
	for id in draft_casts.keys():
		var cast:Dictionary=draft_casts[id];var t:=tower_at(Vector2i(cast.source))
		if t.is_empty() or int(t.id)!=int(id):draft_casts.erase(id);continue
		cast.elapsed=float(cast.elapsed)+dt
		if not cast.impact and float(cast.elapsed)>=float(cast.windup):
			cast.impact=true
			if t.type=="bell":
				var spec:Dictionary=data.towers.bell
				# Bell is a stationary real echo, not a homing projectile.
				for e in enemies:
					if e.hp<=0 or point(e).distance_to(Vector2(cast.target))>float(spec.echoRadius):continue
					cast.contact=true;tower_hit(t,e,float(cast.damage))
					if e.hp>0:e.slow=maxf(e.slow,float(spec.echoSlow))
				add_fx(Vector2(cast.source),Vector2(cast.target),Color(str(spec.color)),"draft_bell_impact",.44,float(spec.echoRadius))
				continue
			for e in enemies:
				if int(e.id)!=int(cast.enemy) or e.hp<=0:continue
				if point(e).distance_to(Vector2(t.cell))>guardian_range(t)+.35:break
				cast.target=point(e);cast.contact=true
				tower_hit(t,e,float(cast.damage))
				var ink:=Color(str(data.towers[t.type].color))
				if t.type=="nova":
					for neighbor in enemies:
						if not is_same(neighbor,e) and neighbor.hp>0 and point(neighbor).distance_to(Vector2(cast.target))<=1.05:tower_hit(t,neighbor,float(cast.damage))
					add_fx(Vector2(cast.source),Vector2(cast.target),ink,"draft_nova_impact",.42,1.05)
				elif t.type=="gale":add_fx(Vector2(cast.source),Vector2(cast.target),ink,"draft_gale_impact",.42,.48)
				else:add_fx(Vector2(cast.source),Vector2(cast.target),ink,"draft_"+str(t.type)+"_impact",.42,.25)
				break
		if float(cast.elapsed)>=float(cast.duration):draft_casts.erase(id)
func draft_cast_pose(t:Dictionary)->int:
	var c:Dictionary=draft_casts.get(int(t.id),{})
	if c.is_empty():return 0
	if not c.impact:return 1
	return 2 if float(c.elapsed)<float(c.windup)+.15 else 3
func draft_cast_face(t:Dictionary)->int:
	var c:Dictionary=draft_casts.get(int(t.id),{})
	return -1 if not c.is_empty() and float(c.target.x)<float(t.cell.x) else 1
