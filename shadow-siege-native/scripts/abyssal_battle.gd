class_name SiegeAbyssalBattle
extends SiegeTimedGuardianBattle
## Endless survival variant: two entrances, rotating tactical threats, a
## single shared shrine and one earned choice after each survived boss wave.
## It never changes the original 200-wave Survival or campaign catalogue.
const EXTENT:=Vector2i(17,11)
const SHRINE:=Vector2i(16,5)
const BOSSES:Array[String]=["tempest","sovereign","prismoracle","empress","chronarch","regent","matriarch","monarch","rimedragon","archivist"]
const OMENS:Array[String]=["RUSH","BASTION","COVEN"]
var heroic:bool=false
const KIT:Array[String]=["blade","frost","spirit","flame","prism","tide","glacier","thunder","nova","gale","bell","sun","moon","warder","weaver","dial"]
var cleared:int=0
var reward_pending:bool=false
var reward_claims:int=0
var reward_history:Dictionary={}
var custom_recorded:bool=false
var record_started:bool=false
var last_clear_lives:int=0
var last_clear_kills:int=0
var abyssal_reinforcements:int=0
var abyssal_interrupts:int=0
var resolved_seals:Dictionary={}
func _init(catalog:Dictionary,chosen:String="akira",hard:bool=false)->void:
	super(catalog.duplicate(true),0,"normal",chosen)
	survival=true;heroic=hard;map=map.duplicate(true);map.name="Abyssal Convergence";map.waves=2;map.scale=1.35 if heroic else 1.0
	difficulty=difficulty.duplicate(true);difficulty.speed=1.15 if heroic else 1.0
	data.enemies.prismoracle.name="Abyssal Oracle"
	gold=550 if heroic else 650;max_lives=12 if heroic else 18;lives=max_lives;guardian_capacity=28 if heroic else 32
	path.clear();alternate_path.clear();path_cells.clear();map.path=[]
	# Two connected roads weave around separate highlands, join at x=12,
	# then share the last approach. Gates and final shrine are genuine.
	for x in range(7):path.append(Vector2(x,2))
	for y in range(3,5):path.append(Vector2(6,y))
	for x in range(7,13):path.append(Vector2(x,4))
	path.append(Vector2(12,5))
	for x in range(13,17):path.append(Vector2(x,5))
	for x in range(7):alternate_path.append(Vector2(x,8))
	for y in range(7,5,-1):alternate_path.append(Vector2(6,y))
	for x in range(7,13):alternate_path.append(Vector2(x,6))
	alternate_path.append(Vector2(12,5))
	for x in range(13,17):alternate_path.append(Vector2(x,5))
	for p in path:path_cells[Vector2i(p)]=true;map.path.append([int(p.x),int(p.y)])
	for p in alternate_path:path_cells[Vector2i(p)]=true
	for p in [Vector2i(3,1),Vector2i(3,9),Vector2i(8,5),Vector2i(10,5)]:blocked_cells[p]=true
	alternating_pressure=true;hero_cell=Vector2(SHRINE)
	guardian_access={}
	for kind in KIT:guardian_access[kind]=true
	prepare_pressure(1)
func board_extent()->Vector2i:return EXTENT
func move_hero(_cell:Vector2i)->bool:return false
func place(cell:Vector2i,kind:String)->bool:return phase=="build" and super(cell,kind)
func sell(cell:Vector2i)->bool:return phase=="build" and super(cell)
func upgrade(cell:Vector2i)->bool:return phase=="build" and super(cell)
func omen(number:int)->String:return OMENS[posmod(number-1,OMENS.size())]
func wave_queue(number:int)->Array:
	# Queue length stays bounded; model HP grows with every genuine wave,
	# rather than spawning unbounded simultaneous actors on a phone.
	var n:=mini(48,6+number*2+(2 if heroic else 0))
	var result:Array=[]
	for i in range(n):
		var kind:="scout"
		if omen(number)=="RUSH":
			if i%3==0:kind="swift"
			if number>=4 and i%5==0:kind="hound"
			if number>=11 and i%7==0:kind="hourglass"
		elif omen(number)=="BASTION":
			if i%3==0:kind="armor"
			if number>=2 and i%5==0:kind="shield"
			if number>=8 and i%7==0:kind="titan"
			if number>=14 and i%11==0:kind="opal"
		else:
			if i%3==0:kind="healer"
			if number>=3 and i%5==0:kind="warden"
			if number>=9 and i%7==0:kind="glassmender"
			if number>=15 and i%11==0:kind="nullscribe"
		if number>=20 and i==n-2:kind="riftduelist"
		result.append(kind)
	if number>0 and number%5==0:result.append(BOSSES[posmod(floori(float(number)/5.0)-1,BOSSES.size())])
	return result
## Heroic layers real late pressure onto the ordinary linear wave-health
## scale. Bound the bonus for predictable mobile pacing; no artificial end.
func prepare_pressure(number:int)->void:
	var late:=maxi(0,number-5)
	map.scale=minf(2.8,1.35*(1.0+.07*late)) if heroic else 1.0
	difficulty.speed=minf(1.45,1.15+.02*late) if heroic else 1.0
func begin_wave()->bool:
	if phase!="build" or reward_pending:return false
	# Keep precisely one future slot beyond the next wave. Base battle
	# completion therefore always returns to preparation, never a fake win.
	map.waves=wave+2;prepare_pressure(wave+1)
	return super()
func step(dt:float)->void:
	var previous:=phase
	super(dt)
	if previous=="wave" and phase=="build":
		cleared=wave;last_clear_lives=lives;last_clear_kills=kills;prepare_pressure(wave+1)
		if wave%5==0:reward_pending=true
		changed.emit()
func salvage(kind:String)->bool:
	if phase!="build" or not reward_pending or kind not in ["repair","reinforce"]:return false
	if kind=="repair":
		if lives>=max_lives:return false
		lives=mini(max_lives,lives+3)
	else:gold+=180
	reward_history[cleared]=kind;reward_claims+=1;reward_pending=false;changed.emit();return true

## The original three-seal oracle is a distinct Abyssal encounter only:
## a failed timed seal also opens the OTHER real gate. Interrupting
## with distinct guardian contacts or the actual hero skill prevents it.
func resolve_oracle_seal(e:Dictionary)->void:
	var key:="%d:%d"%[int(e.id),int(e.boss_phase)]
	if resolved_seals.has(key):return
	resolved_seals[key]=true
	super(e)
	if phase!="wave" or e.hp<=0:return
	var other:=1-int(e.lane);var gate:=alternate_path[0] if other==1 else path[0]
	var kinds:Array=["shield","swift"] if int(e.boss_phase)==1 else (["warden","hourglass"] if int(e.boss_phase)==2 else ["nullscribe","hound"])
	for kind in kinds:
		spawn(kind,other);abyssal_reinforcements+=1
	gate_spawn_pulses[other]=GATE_SPAWN_PULSE_TIME
	e["abyssal_release_visual"]=.45
	boss_notice="ABYSSAL SEAL • GATE %d REINFORCEMENTS"%(other+1)
	add_fx(point(e),gate,Color("#a1daff"),"abyssal_gate_call",.65,1.0)
func break_oracle_seal(e:Dictionary)->void:
	var active:bool=e.type=="prismoracle" and e.oracle_charge>0
	super(e)
	if active:
		e["abyssal_release_visual"]=0.0;abyssal_interrupts+=1
		boss_notice="ABYSSAL SEAL SHATTERED • NO REINFORCEMENTS"
func update_oracle(e:Dictionary,dt:float)->void:
	e["abyssal_release_visual"]=maxf(0.0,float(e.get("abyssal_release_visual",0.0))-dt)
	super(e,dt)
func oracle_pose(e:Dictionary)->int:
	if float(e.get("abyssal_release_visual",0.0))>0:return 2
	if e.oracle_charge>0:return 1
	if e.oracle_recover>0:return 3
	return 0
