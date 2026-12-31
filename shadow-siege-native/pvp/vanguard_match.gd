class_name SiegeVanguardMatch
extends SiegeWarEconomyMatch
## Original authoritative Legion-style match, 1v1/2v2/4v4.
## Existing earned-gold sends and bounded income are reused, but
## defense is mobile auto-fighting units, not towers or manual heroes.
const VANGUARD_RULESET:String="vanguard-clash-v1"
const VANGUARD_TICKS:int=900*TICK_RATE
const FORMATION_OPS:Dictionary={"recruit":["seq","op","slot","kind"],"forge":["seq","op","slot"],"release":["seq","op","slot"],"worker":["seq","op"]}
const BASE_EMBER_RATE:=70
const WORKER_EMBER_RATE:=40
const EMBER_CAP:=480
const WORKER_CAP:=6
var embers:Array[int]=[]
var workers:Array[int]=[]
var ember_earned:Array[int]=[]
var last_ember_wave:int=0
var arena_variant:String="classic"
var support_roster:bool=false
var round_start:Array[Dictionary]=[]
var round_receipts:Array[Dictionary]=[]
func _init(catalog:Dictionary,size:int,variant:String="classic",support:bool=false)->void:
	super(catalog,2 if size==1 else size)
	assert(size in [1,2,4] and (variant=="classic" or (variant==SiegeVanguardBoard.PORTRAIT_DUEL and size==1)))
	support_roster=support;arena_variant=variant;team_size=size;grand_shared=size==4;grand_marathon=false
	boards.clear()
	for side in range(2):boards.append(SiegeVanguardBoard.new(catalog,size,variant,support))
	next_seq.resize(size*2);next_seq.fill(0);action_tick.resize(size*2);action_tick.fill(-1);action_count.resize(size*2);action_count.fill(0)
	income_rates.resize(size*2);income_rates.fill(0);income_paid.resize(size*2);income_paid.fill(0)
	embers.resize(size*2);embers.fill(0);workers.resize(size*2);workers.fill(0);ember_earned.resize(size*2);ember_earned.fill(0)
	for seat in range(size*2):round_start.append({});round_receipts.append({})
func tick_limit()->int:return VANGUARD_TICKS
func worker_price(seat:int)->int:
	return -1 if not valid_seat(seat) or workers[seat]>=WORKER_CAP else 60+workers[seat]*25
func ember_rate(seat:int)->int:
	return BASE_EMBER_RATE+WORKER_EMBER_RATE*workers[seat] if valid_seat(seat) else 0
func buy_worker(seat:int)->bool:
	if finished or phase!="build" or not valid_seat(seat) or forfeited.has(seat) or ready.has(seat):return false
	var cost:=worker_price(seat)
	if cost<0:return false
	var board:=boards[team_of(seat)];var local:=seat%team_size
	if board.seat_gold[local]<cost:return false
	board.seat_gold[local]-=cost;workers[seat]+=1;return true
func spend_ember(seat:int,command:Dictionary)->Dictionary:
	# Competitively fair second resource: earned on clears, not bought
	# with actual money or transferred from another seat.
	if finished or not valid_seat(seat) or forfeited.has(seat):return reject("closed")
	if command.size()!=4 or not command.has_all(["seq","kind","gate"]):return reject("bad_fields")
	if not exact_int(command.seq,0,tick_limit()*ACTIONS_PER_TICK) or int(command.seq)!=next_seq[seat]:return reject("sequence")
	if action_tick[seat]!=tick:action_tick[seat]=tick;action_count[seat]=0
	if action_count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	action_count[seat]+=1;next_seq[seat]+=1
	var response:Dictionary={"ok":false,"seq":next_seq[seat],"reason":"send_unavailable"}
	var side:=team_of(seat);var own:=boards[side] as SiegeVanguardBoard;var rival:=boards[1-side] as SiegeVanguardBoard
	var number:=own.wave+1
	if phase!="build" or own.phase!="build" or rival.phase!="build" or number<2 or number>int(own.map.waves) or ready.has(seat):return response
	if not command.kind is String or not PRICES.has(command.kind) or number<int(UNLOCK_WAVE.get(command.kind,99)) or not exact_int(command.gate,0,team_size-1) or sends_for(seat,number)>=MAX_SENDS_PER_SEAT:return response
	var cost:=int(PRICES[command.kind])
	if embers[seat]<cost or not rival.schedule_attack(number,command.kind,int(command.gate)):return response
	embers[seat]-=cost
	var key:="%d:%d"%[seat,number];sent_by_seat[key]=sends_for(seat,number)+1
	var record:Dictionary={"seat":seat,"wave":number,"kind":command.kind,"gate":int(command.gate),"cost":cost}
	send_receipts.append(record)
	income_rates[seat]=mini(INCOME_CAP,income_rates[seat]+int(INCOME_STEP[str(command.kind)]))
	return {"ok":true,"seq":next_seq[seat],"reason":"","receipt":record.duplicate()}
func start_round_receipts()->void:
	for seat in range(team_size*2):
		var b:=boards[team_of(seat)] as SiegeVanguardBoard
		round_start[seat]={"wave":b.wave,"gold":b.seat_gold[seat%team_size],"embers":embers[seat],"income":income_paid[seat],"kills":b.kills,"lives":b.lives}
func complete_round_receipts()->void:
	for seat in range(team_size*2):
		var b:=boards[team_of(seat)] as SiegeVanguardBoard;var before:=round_start[seat]
		if before.is_empty() or b.wave!=int(before.wave):continue
		# Do not fabricate a clear for a forfeited, timed-out, or lost board.
		if b.phase not in ["build","won"] or forfeited.has(seat):continue
		var alive:=0;var roster:=0
		for f in b.fighters:
			if int(f.owner)!=seat%team_size:continue
			roster+=1
			if float(f.hp)>0.0:alive+=1
		round_receipts[seat]={"wave":b.wave,"gold_earned":maxi(0,b.seat_gold[seat%team_size]-int(before.gold)),"income_earned":maxi(0,income_paid[seat]-int(before.income)),"embers_earned":maxi(0,embers[seat]-int(before.embers)),"team_kills":maxi(0,b.kills-int(before.kills)),"shrine_lost":maxi(0,int(before.lives)-b.lives),"fighters_alive":alive,"fighters_total":roster}
		round_start[seat]={}
func advance_tick()->void:
	if finished:return
	var was_wave:=phase=="wave"
	super()
	if not was_wave and phase=="wave" and not finished:start_round_receipts()
	if was_wave and phase=="build" and not finished:
		var completed:=mini(boards[0].wave,boards[1].wave)
		if completed<=last_ember_wave:return
		last_ember_wave=completed
		for seat in range(team_size*2):
			if forfeited.has(seat):continue
			var amount:=mini(EMBER_CAP-embers[seat],ember_rate(seat))
			embers[seat]+=amount;ember_earned[seat]+=amount
	if was_wave and phase!="wave" and (not finished or result.get("reason") in ["battle_complete","combat_time"]):complete_round_receipts()
func submit(seat:int,command:Variant)->Dictionary:
	if not valid_seat(seat) or finished or forfeited.has(seat):return reject("closed")
	if not command is Dictionary or not command.get("op") is String:return reject("bad_command")
	var op:=str(command.op)
	# A client cannot force classic tower commands into this mode.
	if op in ["place","upgrade","sell","priority"]:return reject("fighter_mode")
	if op=="send":return spend_ember(seat,command)
	if not FORMATION_OPS.has(op):return super(seat,command)
	var fields:Array=FORMATION_OPS[op]
	if command.size()!=fields.size() or not fields.all(func(key):return command.has(key)):return reject("bad_fields")
	if not exact_int(command.seq,0,tick_limit()*ACTIONS_PER_TICK) or int(command.seq)!=next_seq[seat]:return reject("sequence")
	if action_tick[seat]!=tick:action_tick[seat]=tick;action_count[seat]=0
	if action_count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	action_count[seat]+=1;next_seq[seat]+=1
	var ok:=false;var board:=boards[team_of(seat)] as SiegeVanguardBoard;var local:=seat%team_size
	if phase=="build" and board.phase=="build" and not ready.has(seat):
		if op=="worker":ok=buy_worker(seat)
		elif exact_int(command.slot,0,63):
			match op:
				"recruit":ok=command.kind is String and board.recruit(local,int(command.slot),str(command.kind))
				"forge":ok=board.upgrade_fighter(local,int(command.slot))
				"release":ok=board.sell_fighter(local,int(command.slot))
	return {"ok":ok,"seq":next_seq[seat],"reason":"" if ok else "illegal_formation"}
func wars_view(seat:int)->Dictionary:
	var view:=super(seat)
	if not view.is_empty():
		view.ruleset=VANGUARD_RULESET;view["send_currency"]="ember";view["embers"]=embers[seat];view["workers"]=workers[seat]
		view["worker_cost"]=worker_price(seat);view["ember_rate"]=ember_rate(seat);view["ember_earned"]=ember_earned[seat];view["ember_cap"]=EMBER_CAP
	return view
func finish(reason:String,forced:int=-2)->void:
	if finished:return
	super(reason,forced);result.ruleset=VANGUARD_RULESET;result["arena"]="vanguard"
	if arena_variant!= "classic":result["arena_variant"]=arena_variant
	if support_roster:
		result["support_roster"]=true;result["healing_casts"]=[(boards[0] as SiegeVanguardBoard).healing_casts,(boards[1] as SiegeVanguardBoard).healing_casts]
	result["fighter_hits"]=[(boards[0] as SiegeVanguardBoard).fighter_hits,(boards[1] as SiegeVanguardBoard).fighter_hits]
	result["fighter_deaths"]=[(boards[0] as SiegeVanguardBoard).fighter_deaths,(boards[1] as SiegeVanguardBoard).fighter_deaths]
