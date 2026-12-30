class_name SiegeAbyssalBattle
extends SiegeTimedGuardianBattle
## Endless survival variant: two entrances, rotating tactical threats, a
## single shared shrine and one earned choice after each survived boss wave.
## It never changes the original 200-wave Survival or campaign catalogue.
const EXTENT:=Vector2i(17,11)
const SHRINE:=Vector2i(16,5)
const BOSSES:Array[String]=["tempest","sovereign","archivist","empress","chronarch","regent","matriarch","monarch","rimedragon","prismoracle"]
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
func _init(catalog:Dictionary,chosen:String="akira",hard:bool=false)->void:
	super(catalog.duplicate(true),0,"normal",chosen)
	survival=true;heroic=hard;map=map.duplicate(true);map.name="Abyssal Convergence";map.waves=2;map.scale=1.35 if heroic else 1.0
	difficulty=difficulty.duplicate(true);difficulty.speed=1.15 if heroic else 1.0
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
func begin_wave()->bool:
	if phase!="build" or reward_pending:return false
	# Keep precisely one future slot beyond the next wave. Base battle
	# completion therefore always returns to preparation, never a fake win.
	map.waves=wave+2
	return super()
func step(dt:float)->void:
	var previous:=phase
	super(dt)
	if previous=="wave" and phase=="build":
		cleared=wave;last_clear_lives=lives;last_clear_kills=kills
		if wave%5==0:reward_pending=true
		changed.emit()
func salvage(kind:String)->bool:
	if phase!="build" or not reward_pending or kind not in ["repair","reinforce"]:return false
	if kind=="repair":
		if lives>=max_lives:return false
		lives=mini(max_lives,lives+3)
	else:gold+=180
	reward_history[cleared]=kind;reward_claims+=1;reward_pending=false;changed.emit();return true
