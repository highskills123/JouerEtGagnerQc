class_name SiegeElementalCovenantBattle
extends SiegeTimedGuardianBattle
## Original ten-wave elemental strategy: two permanent school choices,
## six genuine pair-specific guardian unlocks, real mixed-school contacts
## that resonate once per enemy cooldown. No account or campaign unlocks.
const EXTENT:=Vector2i(17,11)
const SCHOOLS:Array[String]=["ember","frost","storm","arcane"]
const SCHOOL_KIT:Dictionary={"ember":["flame","nova","sun"],"frost":["frost","glacier","tide"],"storm":["thunder","gale","moon"],"arcane":["prism","quill","exorcist"]}
const HYBRIDS:Dictionary={"ember:frost":"bell","ember:storm":"etcher","ember:arcane":"opalspear","frost:storm":"dial","frost:arcane":"warder","storm:arcane":"weaver"}
const SCHOOL_INK:Dictionary={"ember":"#ffaf76","frost":"#99e9ff","storm":"#e6c2ff","arcane":"#a7f2bb"}
const CINDERFROST_SPEC:Dictionary={"name":"Cinderfrost Oracle","symbol":"✶","cost":185,"damage":30,"range":2.30,"interval":1.25,"color":"#c8dfec","twilightBonus":1.65,"desc":"Timed divided-element strike. 65% more damage to an enemy already burning and slowed or frozen; does not create either status itself."}
const CONCORDANCE_SPEC:Dictionary={"name":"Concordance Golem","hp":168,"speed":.88,"bounty":48,"color":"#d1c1a8","symbol":"⬢","leak":2,"armor":.12,"shield":45}
const CONTACT_WINDOW:float=2.5
const LINK_COOLDOWN:float=1.6
var schools:Array[String]=[]
var heroic:bool=false
var resonance_count:int=0
var cinderfrost_synergy_hits:int=0
var concordance_wards_broken:int=0
var resonance_damage:float=0.0
var custom_recorded:bool=false
func _init(catalog:Dictionary,chosen:String="akira",hard:bool=false)->void:
	super(catalog.duplicate(true),0,"normal",chosen)
	data.towers["cinderfrost"]=CINDERFROST_SPEC.duplicate(true);data.enemies["concordance"]=CONCORDANCE_SPEC.duplicate(true)
	heroic=hard;map=map.duplicate(true);map.name="Elemental Covenant";map.waves=10;map.scale=2.15 if hard else 1.20
	difficulty=difficulty.duplicate(true);difficulty.speed=1.22 if hard else 1.0
	map.waveQueues=[
		["scout","swift","armor","swift","scout","healer"],
		["armor","hound","swift","shield","scout","armor","healer","swift"],
		["warden","swift","scarab","hound","armor","healer","shield","swift"],
		["armor","warden","hound","shield","healer","scarab","swift","tempest"],
		["hourglass","armor","hound","scarab","concordance","healer","warden","leech","swift"],
		["opal","warden","concordance","riftduelist","hound","hourglass","healer","shield","opal"],
		["warden","nullscribe","concordance","archivist","hound","armor","leech","riftduelist"],
		["husk","cog","hourglass","opal","warden","healer","riftduelist","concordance","scarab","hound"],
		["cog","husk","riftduelist","hourglass","warden","concordance","nullscribe","healer","chronarch"],
		["opal","warden","hourglass","riftduelist","leech","nullscribe","hound","concordance","prismoracle"]
	]
	if hard:
		for q in map.waveQueues:q.append_array(["armor","hound"])
	gold=460 if hard else 520;max_lives=8 if hard else 12;lives=max_lives;guardian_capacity=20 if hard else 24
	guardian_access={"blade":true,"spirit":true};path.clear();alternate_path.clear();path_cells.clear();map.path=[]
	for lane in range(2):
		for p in covenant_route(lane):
			path_cells[p]=true
			if lane==0:path.append(Vector2(p));map.path.append([p.x,p.y])
			else:alternate_path.append(Vector2(p))
	hero_cell=Vector2(10,5);alternating_pressure=true
	for p in [Vector2i(2,0),Vector2i(2,10),Vector2i(8,1),Vector2i(8,9),Vector2i(14,2),Vector2i(14,8)]:blocked_cells[p]=true
static func covenant_route(lane:int)->Array[Vector2i]:
	var result:Array[Vector2i]=[];var y:=2 if lane==0 else 8;var mid:=4 if lane==0 else 6
	for x in range(6):result.append(Vector2i(x,y))
	result.append(Vector2i(5,3 if lane==0 else 7));result.append(Vector2i(5,mid))
	for x in range(6,11):result.append(Vector2i(x,mid))
	result.append(Vector2i(10,5))
	for x in range(11,17):result.append(Vector2i(x,5))
	return result
func board_extent()->Vector2i:return EXTENT
func school_for(kind:String)->String:
	for school in SCHOOLS:
		if kind in SCHOOL_KIT[school]:return school
	return ""
func school_due()->bool:return phase=="build" and (schools.is_empty() or (wave>=4 and schools.size()==1))
func hybrid()->String:
	if schools.size()!=2:return ""
	var pair:=schools.duplicate();pair.sort_custom(func(a,b):return SCHOOLS.find(a)<SCHOOLS.find(b))
	return str(HYBRIDS.get(pair[0]+":"+pair[1],""))
func choose_school(school:String)->bool:
	if not school_due() or school not in SCHOOLS or school in schools:return false
	schools.append(school)
	for kind in SCHOOL_KIT[school]:guardian_access[kind]=true
	if schools.size()==2:
		guardian_access[hybrid()]=true
		if hybrid()=="bell":guardian_access["cinderfrost"]=true
	changed.emit();return true
func begin_wave()->bool:
	if school_due():return false
	return super()
func place(cell:Vector2i,kind:String)->bool:return phase=="build" and super(cell,kind)
func sell(cell:Vector2i)->bool:return phase=="build" and super(cell)
func upgrade(cell:Vector2i)->bool:return phase=="build" and super(cell)
func step(dt:float)->void:
	if phase=="wave":
		for e in enemies:
			e["covenant_contact_left"]=maxf(0.0,float(e.get("covenant_contact_left",0.0))-dt)
			e["covenant_link_left"]=maxf(0.0,float(e.get("covenant_link_left",0.0))-dt)
			e["concordance_break_left"]=maxf(0.0,float(e.get("concordance_break_left",0.0))-dt)
	super(dt)
func spawn(kind:String,lane:int=-1)->void:
	super(kind,lane)
	if kind=="concordance":
		enemies[-1]["concordance_ward"]=true;enemies[-1]["concordance_break_left"]=0.0
func add_defeat_fx(e:Dictionary)->void:
	super(e)
	if e.type=="concordance" and not defeat_fx.is_empty() and int(defeat_fx[-1].id)==int(e.id):defeat_fx[-1]["concordance_ward"]=bool(e.get("concordance_ward",false))
func hit(e:Dictionary,amount:float,pierce:float=0.0,bypass_shield:bool=false,shield_multiplier:float=1.0,periodic_burn:bool=false)->void:
	if e.type=="concordance" and e.get("concordance_ward",false):amount*=.58
	super(e,amount,pierce,bypass_shield,shield_multiplier,periodic_burn)
func start_custom_guardian_cast(t:Dictionary,e:Dictionary,damage:float)->bool:
	if t.type!="cinderfrost":return super(t,e,damage)
	if draft_casts.has(int(t.id)):return true
	draft_casts[int(t.id)]={"windup":.32,"duration":.65,"kind":"cinderfrost","source":Vector2(t.cell),"target":point(e),"enemy":int(e.id),"elapsed":0.0,"damage":damage,"impact":false,"contact":false}
	return true
func tower_hit(t:Dictionary,e:Dictionary,damage:float)->void:
	var before:=float(e.hp)+float(e.shield)
	var dual:bool=t.type=="cinderfrost" and e.burn>0 and (e.slow>0 or e.freeze>0)
	super(t,e,damage)
	if dual and maxf(0.0,float(e.hp))+float(e.shield)<before:
		cinderfrost_synergy_hits+=1
		add_fx(Vector2(t.cell),point(e),Color("#d4e7ff"),"cinderfrost_dual",.48,.72)
	var school:=school_for(str(t.type))
	if e.hp<=0 or school not in schools or float(e.hp)+float(e.shield)>=before:return
	var previous:=str(e.get("covenant_school",""))
	var window:=float(e.get("covenant_contact_left",0.0))
	var ready:=float(e.get("covenant_link_left",0.0))<=0.0
	e["covenant_school"]=school;e["covenant_contact_left"]=CONTACT_WINDOW
	if previous.is_empty() or previous==school or not ready or window<=0 or previous not in schools:return
	# Real bounded mixed-school damage; not another guardian contact,
	# no recursion, no fourth source for time-lock/Oracle interruption.
	var bonus:=12.0+4.0*clampi(int(t.level),1,5)
	var remaining:=float(e.hp)+float(e.shield)
	if e.type=="concordance" and e.get("concordance_ward",false):
		e["concordance_ward"]=false;e["concordance_break_left"]=.55;concordance_wards_broken+=1
		add_fx(point(e),point(e),Color("#ebd1ff"),"concordance_ward_break",.55,1.15)
	hit(e,bonus)
	var actual:=remaining-maxf(0.0,float(e.hp))-maxf(0.0,float(e.shield))
	if actual<=0:return
	e["covenant_link_left"]=LINK_COOLDOWN;resonance_count+=1;resonance_damage+=actual
	add_fx(Vector2(t.cell),point(e),Color(SCHOOL_INK[school]),"covenant_link",.46,.85)
	attack_fx[-1]["school_from"]=previous;attack_fx[-1]["school_to"]=school

# Shared original Prism Oracle body follows the real timed seal outcome.
var resolved_oracle_phases:Dictionary={}
func resolve_oracle_seal(e:Dictionary)->void:
	var key:="%d:%d"%[int(e.id),int(e.boss_phase)]
	if resolved_oracle_phases.has(key):return
	resolved_oracle_phases[key]=true;super(e);e["covenant_oracle_release"]=.48
func break_oracle_seal(e:Dictionary)->void:
	var active:bool=e.type=="prismoracle" and e.oracle_charge>0
	super(e)
	if active:e["covenant_oracle_release"]=0.0
func update_oracle(e:Dictionary,dt:float)->void:
	e["covenant_oracle_release"]=maxf(0.0,float(e.get("covenant_oracle_release",0.0))-dt)
	super(e,dt)
func oracle_pose(e:Dictionary)->int:
	if float(e.get("covenant_oracle_release",0.0))>0:return 2
	if e.oracle_charge>0:return 1
	if e.oracle_recover>0:return 3
	return 0
