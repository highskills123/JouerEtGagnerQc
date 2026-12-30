class_name SiegeCrownbreakerBattle
extends SiegeTimedGuardianBattle
## Original boss gauntlet: six genuinely different boss encounters, lethal
## boss escapes, constrained formations and a single earned between-boss
## recovery choice. Catalog and old campaign/training remain untouched.
const EXTENT:=Vector2i(15,9)
const BOSSES:Array[String]=["tempest","sovereign","archivist","empress","chronarch","prismoracle"]
const KIT:Array[String]=["blade","spirit","frost","flame","prism","tide","glacier","thunder","nova","gale","bell","sun","moon","warder","weaver","dial","etcher","quill","exorcist"]
const RELICS:Array[String]=["mend","war_chest","renew"]
var heroic:bool=false
var reward_pending:bool=false
var claimed:Dictionary={}
var defeated_bosses:Dictionary={}
var seen_defeats:Dictionary={}
var cleared:int=0
var custom_recorded:bool=false
func _init(catalog:Dictionary,chosen:String="akira",hard:bool=false)->void:
	super(catalog.duplicate(true),0,"normal",chosen)
	heroic=hard;map=map.duplicate(true);map.name="Crownbreaker Sanctum";map.waves=6;map.scale=2.25 if heroic else 1.6
	difficulty=difficulty.duplicate(true);difficulty.speed=1.12 if heroic else 1.0
	map.waveQueues=[
		["armor","swift","tempest","hound"],
		["scarab","sovereign","healer","warden"],
		["shield","archivist","nullscribe","armor"],
		["husk","empress","warden","healer"],
		["hourglass","chronarch","cog","riftduelist"],
		["opal","prismoracle","leech","warden"]
	]
	if heroic:
		for q in map.waveQueues:q.append_array(["hound","armor"])
	max_lives=5 if heroic else 8;lives=max_lives;gold=440 if heroic else 520;guardian_capacity=12 if heroic else 14
	for boss in BOSSES:data.enemies[boss].leak=max_lives
	guardian_access={}
	for id in KIT:guardian_access[id]=true
	path.clear();path_cells.clear();alternate_path.clear();map.path=[]
	for p in crown_route():path.append(Vector2(p));path_cells[p]=true;map.path.append([p.x,p.y])
	hero_cell=path[4]
	for p in [Vector2i(4,1),Vector2i(4,7),Vector2i(10,1),Vector2i(10,7)]:blocked_cells[p]=true
static func crown_route()->Array[Vector2i]:
	var points:Array[Vector2i]=[]
	for x in range(4):points.append(Vector2i(x,4))
	for y in range(5,7):points.append(Vector2i(3,y))
	for x in range(4,8):points.append(Vector2i(x,6))
	for y in range(5,1,-1):points.append(Vector2i(7,y))
	for x in range(8,12):points.append(Vector2i(x,2))
	for y in range(3,5):points.append(Vector2i(11,y))
	for x in range(12,15):points.append(Vector2i(x,4))
	return points
func board_extent()->Vector2i:return EXTENT
func next_boss()->String:return BOSSES[clampi(wave,0,BOSSES.size()-1)] if phase=="build" else BOSSES[clampi(wave-1,0,BOSSES.size()-1)]
func place(cell:Vector2i,kind:String)->bool:return phase=="build" and super(cell,kind)
func sell(cell:Vector2i)->bool:return phase=="build" and super(cell)
func upgrade(cell:Vector2i)->bool:return phase=="build" and super(cell)
func begin_wave()->bool:
	if reward_pending:return false
	return super()
func step(dt:float)->void:
	var previous:=phase
	super(dt)
	for fx in defeat_fx:
		if not fx.boss or fx.type not in BOSSES or seen_defeats.has(int(fx.id)):continue
		seen_defeats[int(fx.id)]=true;defeated_bosses[fx.type]=true
	if previous=="wave" and phase in ["build","won"]:
		cleared=wave
		if phase=="build":reward_pending=true
		changed.emit()
func claim_relic(kind:String)->bool:
	if phase!="build" or not reward_pending or kind not in RELICS:return false
	match kind:
		"mend":
			if lives>=max_lives:return false
			lives=mini(max_lives,lives+2)
		"war_chest":gold+=160
		"renew":
			if skill_cd<=0 and hero_cd<=0:return false
			skill_cd=0;hero_cd=0
	claimed[cleared]=kind;reward_pending=false;changed.emit();return true

# The original Prism Oracle's pose is based on its real seal outcome.
# A successful release may only happen once per actual seal phase.
var resolved_crown_seals:Dictionary={}
func resolve_oracle_seal(e:Dictionary)->void:
	var key:="%d:%d"%[int(e.id),int(e.boss_phase)]
	if resolved_crown_seals.has(key):return
	resolved_crown_seals[key]=true;super(e);e["crown_release_visual"]=.48
func break_oracle_seal(e:Dictionary)->void:
	var active:bool=e.type=="prismoracle" and e.oracle_charge>0
	super(e)
	if active:e["crown_release_visual"]=0.0
func update_oracle(e:Dictionary,dt:float)->void:
	e["crown_release_visual"]=maxf(0.0,float(e.get("crown_release_visual",0.0))-dt)
	super(e,dt)
func oracle_pose(e:Dictionary)->int:
	if float(e.get("crown_release_visual",0.0))>0:return 2
	if e.oracle_charge>0:return 1
	if e.oracle_recover>0:return 3
	return 0
