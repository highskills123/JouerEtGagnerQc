class_name SiegeLegionMatch
extends SiegeVanguardMatch
## Separate casual Legion Camps ruleset; existing ranked Season 1 must
## never use this class or its new draft. Eight actual seat wallets.
const LEGION_RULESET:String="legion-camps-v1"
var draft_policy:String=SiegeLegionDraft.FREE
var draft_seed:int=0
var round_count:int=SiegeLegionDraft.FULL_WAVES
var ranked_eligible:bool=false
func _init(data:Dictionary,policy:String,seed_value:int,rounds:int=SiegeLegionDraft.FULL_WAVES,players:int=4)->void:
	super(data,players,"classic",true)
	assert(players in [1,4] and SiegeLegionDraft.valid_policy(policy))
	draft_policy=policy;draft_seed=seed_value;round_count=rounds
	boards.clear()
	for side in range(2):boards.append(SiegeLegionBoard.new(data,policy,seed_value,rounds,players))
## Trusted local ranked host may mark only a fresh full-length match.
## Private rooms and offline practice never call this.
func authorize_ranked()->bool:
	if tick!=0 or finished or round_count!=SiegeLegionDraft.FULL_WAVES or not next_seq.all(func(n):return int(n)==0):return false
	ranked_eligible=true;return true
func tick_limit()->int:return 3600*TICK_RATE if round_count>6 else VANGUARD_TICKS
func ember_rate(seat:int)->int:return 2+3*workers[seat] if valid_seat(seat) else 0
func advance_tick()->void:
	if finished:return
	var before:=embers.duplicate();var earned_before:=ember_earned.duplicate();var previous_income_wave:=last_ember_wave
	super()
	# Legion uses real time-based lumber from workers rather than the
	# inherited Vanguard clear payout. Remove only that actual payout.
	if last_ember_wave!=previous_income_wave:
		for seat in range(team_size*2):
			var delta:=embers[seat]-int(before[seat])
			embers[seat]=int(before[seat]);ember_earned[seat]=int(earned_before[seat])
			if not round_receipts[seat].is_empty():round_receipts[seat].embers_earned=maxi(0,int(round_receipts[seat].embers_earned)-delta)
	if not finished and tick%TICK_RATE==0:
		for seat in range(team_size*2):
			if forfeited.has(seat):continue
			var amount:=mini(EMBER_CAP-embers[seat],ember_rate(seat))
			embers[seat]+=amount;ember_earned[seat]+=amount
## A recap is published only for an actually completed, surviving wave.
## A leak is a distinct living foe entering King combat, not repeated hits.
func complete_round_receipts()->void:
	super()
	for seat in range(team_size*2):
		var board:=boards[team_of(seat)] as SiegeLegionBoard
		var r:Dictionary=round_receipts[seat]
		if r.is_empty() or int(r.wave)!=board.wave or forfeited.has(seat):continue
		r["lane_leaks"]=board.round_king_leaks[seat%team_size]
		var team_leaks:=0
		for count in board.round_king_leaks:team_leaks+=count
		r["team_leaks"]=team_leaks
		r["king_damage"]=board.king_damage_taken-board.round_damage_start
func recap(seat:int)->Dictionary:
	if not valid_seat(seat):return {}
	var r:Dictionary=round_receipts[seat]
	if not r.has("lane_leaks"):return {}
	return {"wave":r.wave,"gold_earned":r.gold_earned,"income_earned":r.income_earned,"lumber_earned":r.embers_earned,"team_kills":r.team_kills,"lane_leaks":r.lane_leaks,"team_leaks":r.team_leaks,"king_damage":r.king_damage,"fighters_alive":r.fighters_alive,"fighters_total":r.fighters_total}
func submit(seat:int,command:Variant)->Dictionary:
	if command is Dictionary and command.get("op")=="king_upgrade":return submit_king_upgrade(seat,command)
	# The receipt is atomic with the authoritative purchase, not a
	# comparison of two asynchronous HUD snapshots while lumber accrues.
	if command is Dictionary and command.get("op")=="send" and valid_seat(seat):
		var before:=embers[seat];var reply:=super(seat,command)
		if reply.get("ok",false) and reply.get("receipt") is Dictionary:
			reply.receipt["lumber_before"]=before;reply.receipt["lumber_after"]=embers[seat]
		return reply
	# Existing sequencing, rate and phase guarantees apply to all
	# formation actions. This mode alone uses an owned square pad ID.
	if not command is Dictionary or command.get("op") not in ["recruit","forge","release"]:return super(seat,command)
	if not valid_seat(seat) or finished or forfeited.has(seat):return reject("closed")
	var op:=str(command.op);var keys:Array=FORMATION_OPS[op]
	if command.size()!=keys.size() or not keys.all(func(k):return command.has(k)):return reject("bad_fields")
	if not exact_int(command.seq,0,tick_limit()*ACTIONS_PER_TICK) or int(command.seq)!=next_seq[seat]:return reject("sequence")
	if action_tick[seat]!=tick:action_tick[seat]=tick;action_count[seat]=0
	if action_count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	action_count[seat]+=1;next_seq[seat]+=1
	var b:=boards[team_of(seat)] as SiegeLegionBoard;var local:=seat%team_size
	var accepted:=false
	if phase=="build" and b.phase=="build" and not ready.has(seat) and exact_int(command.slot,0,b.owned_pads[local].size()-1):
		match op:
			"recruit":accepted=command.kind is String and b.recruit(local,int(command.slot),str(command.kind))
			"forge":accepted=b.upgrade_fighter(local,int(command.slot))
			"release":accepted=b.sell_fighter(local,int(command.slot))
	return {"ok":accepted,"seq":next_seq[seat],"reason":"" if accepted else "illegal_legion_formation"}
func submit_king_upgrade(seat:int,command:Dictionary)->Dictionary:
	if not valid_seat(seat) or finished or forfeited.has(seat):return reject("closed")
	if command.size()!=3 or not command.has_all(["op","seq","kind"]) or not command.kind is String:return reject("bad_fields")
	if not exact_int(command.seq,0,tick_limit()*ACTIONS_PER_TICK) or int(command.seq)!=next_seq[seat]:return reject("sequence")
	if action_tick[seat]!=tick:action_tick[seat]=tick;action_count[seat]=0
	if action_count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	action_count[seat]+=1;next_seq[seat]+=1
	var board:=boards[team_of(seat)] as SiegeLegionBoard
	var cost:=board.king_upgrade_price(str(command.kind));var accepted:=false
	if phase=="build" and not ready.has(seat) and cost>=0 and embers[seat]>=cost and board.upgrade_king(str(command.kind)):
		embers[seat]-=cost;accepted=true
		income_rates[seat]=mini(INCOME_CAP,income_rates[seat]+int(roundf(cost*.05)))
	return {"ok":accepted,"seq":next_seq[seat],"reason":"" if accepted else "king_upgrade_unavailable"}
func wars_view(seat:int)->Dictionary:
	var view:=super(seat)
	if not view.is_empty():
		view.ruleset=LEGION_RULESET;view.send_currency="lumber"
		view.available=not finished and phase=="build" and int(view.next_wave) in range(2,round_count+1) and int(view.used)<MAX_SENDS_PER_SEAT and not forfeited.has(seat) and not ready.has(seat)
		view["lumber_rate"]=ember_rate(seat)
	return view
func finish(reason:String,forced:int=-2)->void:
	if finished:return
	super(reason,forced);result.ruleset=LEGION_RULESET;result.arena="legion-camps" if team_size==4 else "legion-duel";result["draft_policy"]=draft_policy;result["rounds"]=round_count
	result["king_attacks"]=[(boards[0] as SiegeLegionBoard).king_attacks,(boards[1] as SiegeLegionBoard).king_attacks]
	result["king_damage_taken"]=[(boards[0] as SiegeLegionBoard).king_damage_taken,(boards[1] as SiegeLegionBoard).king_damage_taken]
