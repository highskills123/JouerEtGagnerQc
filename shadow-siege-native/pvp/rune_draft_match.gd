class_name SiegeRuneDraftMatch
extends RefCounted
## Isolated competitive custom mode. Two real independent battle models
## use the same seed, difficulty, starting kit and actual wave queues.
## Commands are seat-scoped; scores/time are always derived here.
const TICK_RATE:int=30
const BUILD_TICKS:int=60*TICK_RATE
const MAX_TICKS:int=45*60*TICK_RATE
const ACTIONS_PER_TICK:int=4
const FIELDS:Dictionary={"draft":["seq","op","kind"],"build":["seq","op","kind","x","y"],"upgrade":["seq","op","x","y"],"sell":["seq","op","x","y"],"cast":["seq","op","x","y"],"ready":["seq","op"]}
var boards:Array[SiegeRuneDraftBattle]=[]
var seed_value:int
var heroic:bool
var next_seq:Array[int]=[0,0]
var last_tick:Array[int]=[-1,-1]
var count:Array[int]=[0,0]
var combat_ticks:Array[int]=[0,0]
var ready:Dictionary={}
var tick:int=0
var build_left:int=BUILD_TICKS
var phase:String="build"
var round_number:int=0
var finished:bool=false
var winner:int=-1
var result:Dictionary={}
func _init(catalog:Dictionary,seed_id:int,hard:bool=false)->void:
	seed_value=clampi(seed_id,1,2147483646);heroic=hard
	boards=[SiegeRuneDraftBattle.new(catalog,seed_value,heroic),SiegeRuneDraftBattle.new(catalog,seed_value,heroic)]
func reject(reason:String)->Dictionary:return {"ok":false,"reason":reason}
func exact(v:Variant,a:int,b:int)->bool:return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=a and v<=b
func valid_seat(seat:int)->bool:return seat>=0 and seat<2
func submit(seat:int,msg:Variant)->Dictionary:
	if finished or not valid_seat(seat):return reject("closed")
	if not msg is Dictionary or not msg.get("op") is String or not FIELDS.has(msg.op):return reject("bad_command")
	var fields:Array=FIELDS[msg.op]
	if msg.size()!=fields.size() or not fields.all(func(key):return msg.has(key)):return reject("bad_fields")
	if not exact(msg.seq,0,MAX_TICKS*ACTIONS_PER_TICK) or int(msg.seq)!=next_seq[seat]:return reject("sequence")
	if last_tick[seat]!=tick:last_tick[seat]=tick;count[seat]=0
	if count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	count[seat]+=1;next_seq[seat]+=1
	var b:=boards[seat];var prep:=phase=="build" and b.phase=="build" and not ready.has(seat);var ok:=false
	match msg.op:
		"draft":ok=prep and msg.kind is String and b.choose_guardian(msg.kind)
		"ready":
			ok=prep and not b.chosen_this_wave.is_empty()
			if ok:ready[seat]=true
		"build","upgrade","sell","cast":
			var extent:=b.board_extent()
			if exact(msg.x,0,extent.x-1) and exact(msg.y,0,extent.y-1):
				var cell:=Vector2i(int(msg.x),int(msg.y))
				match msg.op:
					"build":ok=prep and msg.kind is String and b.place(cell,msg.kind)
					"upgrade":ok=prep and b.upgrade(cell)
					"sell":ok=prep and b.sell(cell)
					"cast":ok=phase=="wave" and b.phase=="wave" and b.cast(cell)
	return {"ok":ok,"seq":next_seq[seat],"reason":"" if ok else "illegal_action"}
func start_round()->void:
	# Timeout cannot force an illegal draft or submit a fictitious purchase.
	# Both seats receive the same rule: first offered guardian if undecided.
	for b in boards:
		if b.chosen_this_wave.is_empty() and (b.offers.is_empty() or not b.choose_guardian(b.offers[0])):finish("invalid_draft");return
	for b in boards:
		if not b.begin_wave():finish("invalid_state");return
	round_number+=1;ready.clear();phase="wave"
func advance_tick()->void:
	if finished:return
	tick+=1
	if tick>=MAX_TICKS:finish("timeout");return
	if phase=="build":
		build_left=maxi(0,build_left-1)
		if build_left==0 or ready.size()==2:start_round()
		return
	for seat in range(2):
		var b:=boards[seat]
		if b.phase=="wave":
			combat_ticks[seat]+=1;b.step(1.0/TICK_RATE)
	# Faster board waits for the other: no preparation or next-wave
	# advantage until both real simulations complete the current round.
	if boards.any(func(b):return b.phase=="wave"):return
	if boards.any(func(b):return b.phase in ["won","lost"]):finish("battle_complete");return
	if boards.all(func(b):return b.phase=="build"):
		phase="build";ready.clear();build_left=BUILD_TICKS
	else:finish("invalid_state")
func score(seat:int)->Array[int]:
	var b:=boards[seat]
	var cleared:=b.wave if b.phase in ["won","build"] else maxi(0,b.wave-1)
	return [cleared,b.lives,b.kills,combat_ticks[seat]]
func decide()->int:
	var a:=score(0);var b:=score(1)
	## KOs are display-only: a split/summon must not reward a failed interruption.
	for i in range(2):
		if a[i]!=b[i]:return 0 if a[i]>b[i] else 1
	if a[3]!=b[3]:return 0 if a[3]<b[3] else 1
	return -1
func finish(reason:String)->void:
	if finished:return
	finished=true;phase="finished";winner=decide() if reason in ["battle_complete","timeout"] else -1
	result={"winner":winner,"reason":reason,"seed":seed_value,"heroic":heroic,"score":[score(0),score(1)],"drafted":[boards[0].drafted.duplicate(),boards[1].drafted.duplicate()]}
func forfeit(seat:int,reason:String="forfeit")->void:
	if finished or not valid_seat(seat):return
	finish(reason);winner=1-seat;result.winner=winner
func frame(seat:int)->Dictionary:
	if not valid_seat(seat):return {}
	var b:=boards[seat];var other:=1-seat
	var f:=SiegeLocalCombatProjection.snapshot(b)
	for t in f.towers:
		var real:=b.tower_at(Vector2i(int(t.cell[0]),int(t.cell[1])))
		t["range"]=b.guardian_range(real);t["upgrade_cost"]=b.upgrade_price_for_tower(real);t["sell_value"]=b.sell_value_for_tower(real)
	f["skill_cd"]=b.skill_cd;f["capacity"]=b.guardian_capacity
	f["seat"]=0 # local rendering owns all visible towers; actual authenticated seat separate
	f["player_seat"]=seat;f["seed"]=seed_value;f["heroic"]=heroic;f["seq"]=next_seq[seat];f["tick"]=tick
	f["phase"]=phase;f["board_phase"]=b.phase;f["round"]=round_number;f["wave"]=b.wave;f["gold"]=b.gold
	f["lives"]=b.lives;f["max_lives"]=b.max_lives;f["build_left"]=build_left
	f["offers"]=b.offers.duplicate() if phase=="build" and not ready.has(seat) else []
	f["drafted"]=b.drafted.duplicate();f["chosen"]=b.chosen_this_wave
	f["ready"]=ready.has(seat);f["rival_ready"]=ready.has(other)
	f["score"]=score(seat);f["rival_score"]=score(other)
	if finished:f["result"]=result.duplicate(true)
	return f
