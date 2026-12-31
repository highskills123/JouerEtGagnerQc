class_name SiegeCoopHeroDefenseBattle
extends SiegeHeroDefenseBattle
## One actual wave queue, enemy list and sanctuary. Each authenticated seat
## will own a separate hero context; this simulation core accepts only seat-
## scoped legal commands and never runs a second enemy movement pass.
const MAX_SEATS:int=4
var seats:Array[Dictionary]=[]
var reward_cursor:int=0
var team_size:int=0
var total_earned_gold:int=0
func _init(catalog:Dictionary,chosen:Array[String],hard:bool=false)->void:
	super(catalog,chosen[0] if not chosen.is_empty() and catalog.heroes.has(chosen[0]) else "akira",hard)
	if chosen.size() not in [2,4] or not chosen.all(func(id):return catalog.heroes.has(id)):
		return
	team_size=chosen.size()
	seats.append(capture())
	for i in range(1,team_size):
		var shards:Array[Dictionary]=[]
		seats.append({"id":chosen[i],"hero":{},"base":catalog.heroes[chosen[i]].duplicate(true),"cell":path[mini(i*4+2,path.size()-1)],"move_cd":0.0,"attack_cd":0.0,"skill_cd":0.0,"seal":0.0,"pulse":0.0,"relocation":{},"swing":{},"shards":shards,"gold":220,"gear":{"edge":0,"focus":0,"stride":0},"casts":0})
		restore(seats[i]);rebuild_hero();seats[i]=capture()
	restore(seats[0])
	# More squads and tougher enemies, not four duplicate battle boards.
	map.name="Hero Defense • Echo Gate Co-op"
	map.scale=float(map.scale)*(1.68 if team_size==2 else 3.65) if heroic else float(map.scale)*(1.35 if team_size==2 else 1.7)
	difficulty=difficulty.duplicate(true);difficulty.speed=(1.45 if team_size==2 else 1.72) if heroic else 1.12
	for i in range(map.waveQueues.size()):
		var extra:Array=["armor","swift","shield"] if i<4 else ["warden","sovereign"]
		map.waveQueues[i].append_array(extra)
		if team_size==4:map.waveQueues[i].append_array(extra)
	max_lives=(12 if heroic else 16) if team_size==2 else (16 if heroic else 24)
	lives=max_lives
func capture()->Dictionary:
	return {"id":hero_id,"hero":hero,"base":base_hero,"cell":hero_cell,"move_cd":hero_cd,"attack_cd":hero_attack_cd,"skill_cd":skill_cd,"seal":hero_seal_time,"pulse":skill_ready_pulse,"relocation":hero_relocation_fx,"swing":hero_swing,"shards":ice_shards,"gold":gold,"gear":equipment,"casts":spell_casts}
func restore(s:Dictionary)->void:
	hero_id=s.id;hero=s.hero;base_hero=s.base;hero_cell=s.cell
	hero_cd=s.move_cd;hero_attack_cd=s.attack_cd;skill_cd=s.skill_cd;hero_seal_time=s.seal;skill_ready_pulse=s.pulse
	hero_relocation_fx=s.relocation;hero_swing=s.swing;ice_shards=s.shards
	gold=s.gold;equipment=s.gear;spell_casts=s.casts
func valid_seat(seat:int)->bool:return seat>=0 and seat<team_size
func seat_state(seat:int)->Dictionary:
	if not valid_seat(seat):return {}
	var s:=capture() if seat==0 else seats[seat]
	# Never return mutable model dictionaries from the authoritative core.
	return {"seat":seat,"id":s.id,"cell":[int(s.cell.x),int(s.cell.y)],"gold":int(s.gold),"gear":s.gear.duplicate(),"move_cd":float(s.move_cd),"skill_cd":float(s.skill_cd),"casts":int(s.casts),"level":hero_level,"damage":float(s.hero.damage),"range":float(s.hero.range)}
func seat_move(seat:int,cell:Vector2i)->bool:
	if not valid_seat(seat) or phase not in ["wave","build"]:return false
	seats[0]=capture();restore(seats[seat]);var ok:=super.move_hero(cell);seats[seat]=capture();restore(seats[0]);return ok
func seat_cast(seat:int,cell:Vector2i)->bool:
	if not valid_seat(seat) or not Rect2i(Vector2i.ZERO,board_extent()).has_point(cell):return false
	seats[0]=capture();restore(seats[seat]);var ok:=super.cast(cell);seats[seat]=capture();restore(seats[0]);return ok
func seat_equip(seat:int,kind:String)->bool:
	if not valid_seat(seat):return false
	seats[0]=capture();restore(seats[seat]);var ok:=super.equip(kind);seats[seat]=capture();restore(seats[0]);return ok
func advance_hero_combat(dt:float)->void:
	# Seat zero's cooldowns already advanced in the base wave. Other
	# independent heroes use the identical attack and real projectile pass.
	super(dt)
	if team_size<=1:return
	seats[0]=capture()
	for i in range(1,team_size):
		restore(seats[i]);advance_hero_cooldowns(dt);super(dt);seats[i]=capture()
	restore(seats[0])
func advance_extra_visuals(dt:float)->void:
	for i in range(1,team_size):
		var s:=seats[i];s.pulse=maxf(0.0,float(s.pulse)-dt)
		if not s.relocation.is_empty():
			s.relocation.time=maxf(0.0,float(s.relocation.time)-dt)
			if s.relocation.time<=0.0:s.relocation.clear()
func begin_wave()->bool:
	if team_size==0:return false
	var ok:=super()
	if ok:
		seats[0]=capture()
		for s in seats:s.seal=0.0
	return ok
func step(dt:float)->void:
	if team_size==0:return
	var prior_gold:=gold
	var prior_level:=hero_level
	advance_extra_visuals(dt)
	super(dt)
	# The real battle credits bounty and wave rewards once. Split the
	# integer amount fairly with a rotating remainder, no duplicated gold.
	var gained:=maxi(0,gold-prior_gold);total_earned_gold+=gained
	gold=prior_gold;seats[0]=capture()
	var quotient:=gained/team_size;var remainder:=gained%team_size
	for i in range(team_size):seats[i].gold+=quotient
	for i in range(remainder):
		seats[reward_cursor].gold+=1;reward_cursor=(reward_cursor+1)%team_size
	for i in range(1,team_size):
		restore(seats[i])
		if hero_level!=prior_level:rebuild_hero()
		if phase!="wave":hero_swing.clear();ice_shards.clear()
		seats[i]=capture()
	restore(seats[0])

# One immutable visual frame, with every real hero and actual in-flight
# ice shards; only the requesting seat's private economy is included.
func projection(seat:int)->Dictionary:
	if not valid_seat(seat):return {}
	var primary:=capture()
	var frame:=SiegeLocalCombatProjection.snapshot(self)
	var heroes:Array=[]
	for i in range(team_size):
		if i>0:restore(seats[i])
		var row:=SiegeLocalCombatProjection.hero_state(self)
		row["owner"]=i;heroes.append(row)
		if i>0:frame.projectiles.append_array(SiegeLocalCombatProjection.ice_projectiles(self))
		if i==seat:frame.shrine_guardian=row
	restore(primary)
	frame["heroes"]=heroes;frame["seat"]=seat;frame["own"]=seat_state(seat)
	frame["team_xp"]=earned_xp;frame["xp_per_level"]=XP_PER_LEVEL
	frame["wave"]=wave;frame["phase"]=phase;frame["lives"]=lives;frame["max_lives"]=max_lives;frame["kills"]=kills
	return frame
