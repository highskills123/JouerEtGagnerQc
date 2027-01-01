class_name SiegeLegionPractice
extends RefCounted
var game:SiegeLegionMatch
var paused:bool=false
var records:SiegeCustomRecords
var record_saved:bool=false
var accumulator:float=0.0
var planned_wave:int=-1
var ai_actions:Dictionary={}
var human_response:Dictionary={}
func _init(data:Dictionary,policy:String,rounds:int=30,seed_value:int=-1,players:int=4)->void:
	var chosen_seed:=int(Crypto.new().generate_random_bytes(4).hex_encode().hex_to_int()) if seed_value<0 else seed_value
	game=SiegeLegionMatch.new(data,policy,chosen_seed,rounds,players);records=SiegeCustomRecords.new()
func frame()->Dictionary:return SiegeLegionProjection.snapshot(game,0,[],true)
func human(op:String,fields:Dictionary={})->bool:
	if paused or game.finished:return false
	var command:=fields.duplicate();command.op=op;command.seq=game.next_seq[0]
	human_response=game.submit(0,command);return bool(human_response.ok)
func action(seat:int,op:String,fields:Dictionary={})->bool:
	var command:=fields.duplicate();command.op=op;command.seq=game.next_seq[seat]
	return bool(game.submit(seat,command).ok)
func ai_act(seat:int)->void:
	var b:=game.boards[game.team_of(seat)] as SiegeLegionBoard;var lane:=seat%game.team_size
	var attempts:=int(ai_actions.get(seat,0))
	if attempts>=8:action(seat,"ready");return
	ai_actions[seat]=attempts+1
	if b.wave>0 and game.sends_for(seat,b.wave+1)==0 and game.embers[seat]>=110:
		if action(seat,"send",{"kind":"armor","gate":(lane+b.wave)%game.team_size}):return
	var count:=b.fighter_count(lane)
	var cost:=game.worker_price(seat)
	if count>=3 and game.workers[seat]<(1 if b.wave<4 else 2) and cost>=0 and b.seat_gold[lane]>=cost and action(seat,"worker"):return
	var available:=b.choices_for(lane)
	# Prefer roles selected by the actual current draft. First tank and
	# ranged unit, then strongest affordable choice based only on own data.
	var picks:Array[String]=available.duplicate()
	if count==0:picks.assign(available.filter(func(k):return k in SiegeLegionDraft.FRONTLINE))
	elif count==1:picks.assign(available.filter(func(k):return k in SiegeLegionDraft.RANGED))
	if count<4:picks.sort_custom(func(a,b):return int(SiegeVanguardBoard.role_spec(a).cost)<int(SiegeVanguardBoard.role_spec(b).cost))
	else:picks.sort_custom(func(a,b):return int(SiegeVanguardBoard.role_spec(a).damage)>int(SiegeVanguardBoard.role_spec(b).damage))
	if count<SiegeVanguardBoard.ROSTER_CAP:
		for kind in picks:
			if b.seat_gold[lane]<int(SiegeVanguardBoard.role_spec(kind).cost):continue
			var slot:=0
			for candidate in [10,20,30,40,5,15,25,35,45,50]:
				if candidate in b.formation_slots(lane) and b.fighter_in_slot(lane,candidate).is_empty():slot=candidate;break
			if action(seat,"recruit",{"kind":kind,"slot":slot}):return
	if b.wave>1:
		for unit in b.fighters:
			if int(unit.owner)!=lane:continue
			var price:=b.upgrade_price_fighter(lane,int(unit.pad))
			if price>0 and b.seat_gold[lane]>=price and action(seat,"forge",{"slot":int(unit.pad)}):return
	action(seat,"ready")
func advance(delta:float)->void:
	if paused or game.finished:return
	accumulator+=clampf(delta,0,.25);var steps:=0
	while accumulator>=1.0/SiegeSharedMatch.TICK_RATE and steps<12 and not game.finished:
		accumulator-=1.0/SiegeSharedMatch.TICK_RATE;steps+=1
		if game.phase=="build":
			if planned_wave!=game.boards[0].wave:planned_wave=game.boards[0].wave;ai_actions.clear()
			for seat in range(1,game.team_size*2):
				if not game.ready.has(seat) and (game.tick+seat)%6==0:ai_act(seat)
		game.advance_tick()
		if game.finished:record_saved=records.record_legion(game)
