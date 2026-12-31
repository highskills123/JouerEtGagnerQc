class_name SiegeVanguardPractice
extends RefCounted
## Genuine offline AI rehearsal. All seats use the same authoritative
## match commands, currency, capacity and send limits. Never network/RP.
const AI_INTERVAL:=6
var game:SiegeVanguardMatch
var difficulty:String="standard"
var records:SiegeCustomRecords
var record_saved:bool=false
var paused:bool=false
var suspended:bool=false
var accumulator:float=0
var planned_wave:int=-1
var ai_actions:Dictionary={}
func _init(data:Dictionary,size:int,variant:String="classic",level:String="standard")->void:
	difficulty="veteran" if level=="veteran" else "standard"
	game=SiegeVanguardMatch.new(data,size,variant,true);records=SiegeCustomRecords.new()
func frame()->Dictionary:return SiegeVanguardProjection.snapshot(game,0)
func human(op:String,extra:Dictionary={})->bool:
	if game.finished or paused or suspended:return false
	return action(0,op,extra)
func action(seat:int,op:String,extra:Dictionary={})->bool:
	var packet:=extra.duplicate();packet["op"]=op;packet["seq"]=game.next_seq[seat]
	var accepted:=bool(game.submit(seat,packet).ok)
	if accepted and difficulty=="veteran" and seat>0 and op in ["recruit","worker","send","forge"] and OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_VANGUARD_VETERAN_ACTION ",seat," ",op)
	return accepted
func ai_act(seat:int)->void:
	if difficulty=="veteran":veteran_ai_act(seat);return
	var local:=seat%game.team_size;var b:=game.boards[game.team_of(seat)] as SiegeVanguardBoard
	var attempts:=int(ai_actions.get(seat,0));var wave:=b.wave+1
	if attempts>=6:action(seat,"ready");return
	ai_actions[seat]=attempts+1
	# Spend only one's own earned Ember, which also improves later gold
	# income. No read of hidden opposing fighter formations/resources.
	if wave>=2 and game.sends_for(seat,wave)==0:
		var send_kind:="armor" if local%2==0 else "scout"
		if wave>=3 and game.embers[seat]>=185:send_kind="healer"
		elif game.embers[seat]<int(SiegeTowerWarsMatch.PRICES[send_kind]):send_kind="scout"
		if game.embers[seat]>=int(SiegeTowerWarsMatch.PRICES[send_kind]) and action(seat,"send",{"kind":send_kind,"gate":(local+wave)%game.team_size}):return
	var count:=b.fighter_count(local)
	if count>=4 and game.workers[seat]<(1 if wave<3 else 2):
		var cost:=game.worker_price(seat)
		if cost>=0 and b.seat_gold[local]>=cost and action(seat,"worker"):return
	var roles:=["bulwark","ranger","arcanist","vanguard","ranger","vanguard","arcanist","bulwark"]
	if count<b.ROSTER_CAP:
		var kind:String=roles[count]
		if b.seat_gold[local]<int(b.ROLES[kind].cost):kind="vanguard"
		if b.seat_gold[local]>=int(b.ROLES[kind].cost):
			for slot in range(6,b.routes[local].size()-2,2):
				if not b.fighter_in_slot(local,slot).is_empty():continue
				if action(seat,"recruit",{"kind":kind,"slot":slot}):return
	if wave>1:
		for f in b.fighters:
			if int(f.owner)!=local:continue
			var cost:=b.upgrade_price_fighter(local,int(f.home))
			if cost>=0 and b.seat_gold[local]>=cost and action(seat,"forge",{"slot":int(f.home)}):return
	action(seat,"ready")
## Veteran uses only its own legal resources and commands. No
## hidden opponent roster, wallet, damage multiplier or extra starting coin.
func veteran_ai_act(seat:int)->void:
	var local:=seat%game.team_size;var b:=game.boards[game.team_of(seat)] as SiegeVanguardBoard
	var attempts:=int(ai_actions.get(seat,0));var wave:=b.wave+1
	if attempts>=10:action(seat,"ready");return
	ai_actions[seat]=attempts+1
	if wave>=2 and game.sends_for(seat,wave)<SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT:
		# Spend saved Ember on highest affordable legal pressure, using
		# deterministic lane rotation rather than hidden enemy knowledge.
		var affordable_order:=["scout","armor","hound","shield","warden","healer","scarab"] if wave<=3 and game.income_rates[seat]<game.INCOME_CAP else ["scarab","healer","warden","hound","shield","armor","scout"]
		for kind in affordable_order:
			if wave<int(SiegeTowerWarsMatch.UNLOCK_WAVE[kind]) or game.embers[seat]<int(SiegeTowerWarsMatch.PRICES[kind]):continue
			var gate:=(local+wave+game.sends_for(seat,wave))%game.team_size
			if action(seat,"send",{"kind":kind,"gate":gate}):return
	var count:=b.fighter_count(local)
	var target_workers:=1 if wave==1 else (2 if wave<4 else 3)
	if count>=4 and game.workers[seat]<target_workers:
		var price:=game.worker_price(seat)
		if price>=0 and b.seat_gold[local]>=price and action(seat,"worker"):return
	var roles:=["bulwark","ranger","arcanist","vanguard","arcanist","ranger","arcanist","bulwark"]
	var slots:=[6,8,10,12,7,9,11,4]
	if count<b.ROSTER_CAP:
		var kind:String=roles[count]
		if b.seat_gold[local]<int(SiegeVanguardBoard.role_spec(kind).cost):kind="vanguard"
		if b.seat_gold[local]>=int(SiegeVanguardBoard.role_spec(kind).cost):
			# Keep the original opening stable, then fill nearer firing
			# positions and add a second frontline. All slots are legal.
			var preferred:=int(slots[count])
			var candidates:Array= [preferred]
			candidates.append_array(b.formation_slots(local))
			for slot in candidates:
				if int(slot) not in b.formation_slots(local) or not b.fighter_in_slot(local,int(slot)).is_empty():continue
				if action(seat,"recruit",{"kind":kind,"slot":int(slot)}):return
	if wave>1:
		# Improve actual low-tier frontline and caster survivability.
		var owned:Array[Dictionary]=[]
		for f in b.fighters:
			if int(f.owner)==local:owned.append(f)
		owned.sort_custom(func(a:Dictionary,c:Dictionary):return int(a.level)<int(c.level) if int(a.level)!=int(c.level) else int(a.home)<int(c.home))
		for f in owned:
			var cost:=b.upgrade_price_fighter(local,int(f.home))
			if cost>=0 and b.seat_gold[local]>=cost and action(seat,"forge",{"slot":int(f.home)}):return
	action(seat,"ready")
func advance(delta:float)->void:
	if game.finished or paused or suspended:return
	accumulator+=clampf(delta,0.0,.25);var steps:=0
	while accumulator>=1.0/SiegeSharedMatch.TICK_RATE and steps<12 and not game.finished:
		accumulator-=1.0/SiegeSharedMatch.TICK_RATE;steps+=1
		if game.phase=="build":
			if planned_wave!=game.boards[0].wave:planned_wave=game.boards[0].wave;ai_actions.clear()
			for seat in range(1,game.team_size*2):
				if not game.ready.has(seat) and (game.tick+seat)%AI_INTERVAL==0:ai_act(seat)
		game.advance_tick()
		if game.finished:record_saved=records.record_vanguard(self)
func set_paused(value:bool)->void:paused=value;accumulator=0
func set_suspended(value:bool)->void:suspended=value;accumulator=0
