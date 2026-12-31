class_name SiegeVanguardMatch
extends SiegeWarEconomyMatch
## Original authoritative Legion-style match, 1v1/2v2/4v4.
## Existing earned-gold sends and bounded income are reused, but
## defense is mobile auto-fighting units, not towers or manual heroes.
const VANGUARD_RULESET:String="vanguard-clash-v1"
const VANGUARD_TICKS:int=900*TICK_RATE
const FORMATION_OPS:Dictionary={"recruit":["seq","op","slot","kind"],"forge":["seq","op","slot"],"release":["seq","op","slot"]}
func _init(catalog:Dictionary,size:int)->void:
	super(catalog,2 if size==1 else size)
	assert(size in [1,2,4])
	team_size=size;grand_shared=size==4;grand_marathon=false
	boards.clear()
	for side in range(2):boards.append(SiegeVanguardBoard.new(catalog,size))
	next_seq.resize(size*2);next_seq.fill(0);action_tick.resize(size*2);action_tick.fill(-1);action_count.resize(size*2);action_count.fill(0)
	income_rates.resize(size*2);income_rates.fill(0);income_paid.resize(size*2);income_paid.fill(0)
func tick_limit()->int:return VANGUARD_TICKS
func submit(seat:int,command:Variant)->Dictionary:
	if not valid_seat(seat) or finished or forfeited.has(seat):return reject("closed")
	if not command is Dictionary or not command.get("op") is String:return reject("bad_command")
	var op:=str(command.op)
	# A client cannot force classic tower commands into this mode.
	if op in ["place","upgrade","sell","priority"]:return reject("fighter_mode")
	if not FORMATION_OPS.has(op):return super(seat,command)
	var fields:Array=FORMATION_OPS[op]
	if command.size()!=fields.size() or not fields.all(func(key):return command.has(key)):return reject("bad_fields")
	if not exact_int(command.seq,0,tick_limit()*ACTIONS_PER_TICK) or int(command.seq)!=next_seq[seat]:return reject("sequence")
	if action_tick[seat]!=tick:action_tick[seat]=tick;action_count[seat]=0
	if action_count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	action_count[seat]+=1;next_seq[seat]+=1
	var ok:=false;var board:=boards[team_of(seat)] as SiegeVanguardBoard;var local:=seat%team_size
	if phase=="build" and board.phase=="build" and not ready.has(seat) and exact_int(command.slot,0,63):
		match op:
			"recruit":ok=command.kind is String and board.recruit(local,int(command.slot),str(command.kind))
			"forge":ok=board.upgrade_fighter(local,int(command.slot))
			"release":ok=board.sell_fighter(local,int(command.slot))
	return {"ok":ok,"seq":next_seq[seat],"reason":"" if ok else "illegal_formation"}
func wars_view(seat:int)->Dictionary:
	var view:=super(seat)
	if not view.is_empty():view.ruleset=VANGUARD_RULESET
	return view
func finish(reason:String,forced:int=-2)->void:
	if finished:return
	super(reason,forced);result.ruleset=VANGUARD_RULESET;result["arena"]="vanguard"
	result["fighter_hits"]=[(boards[0] as SiegeVanguardBoard).fighter_hits,(boards[1] as SiegeVanguardBoard).fighter_hits]
	result["fighter_deaths"]=[(boards[0] as SiegeVanguardBoard).fighter_deaths,(boards[1] as SiegeVanguardBoard).fighter_deaths]
