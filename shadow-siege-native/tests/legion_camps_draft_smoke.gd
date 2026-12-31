extends SceneTree
func _initialize()->void:call_deferred("run")
func action(m:SiegeLegionMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var row:=extra.duplicate();row["op"]=op;row["seq"]=m.next_seq[seat]
	return bool(m.submit(seat,row).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	assert(SiegeLegionGeometry.EXTENT==Vector2i(27,36) and SiegeLegionGeometry.COMBINED_EXTENT==Vector2i(57,36))
	var routes:=SiegeLegionGeometry.routes();var all_pads:Dictionary={}
	for seat in range(4):
		var square:=SiegeLegionGeometry.sector(seat)
		assert(square.size==Vector2i(13,13))
		var road:Array=routes[seat]
		assert(road.size()==60 and road[38]==Vector2(13,13) and road[-1]==Vector2(13,34))
		for i in range(1,road.size()):assert(road[i].distance_to(road[i-1])==1.0)
		for p in SiegeLegionGeometry.pads(seat):
			assert(square.has_point(p) and not all_pads.has(p) and Vector2(p) not in road)
			assert(SiegeLegionGeometry.pad_home(seat,p,road)>=4)
			all_pads[p]=seat
	assert(SiegeLegionGeometry.overview_cell(0,Vector2(0,2))==Vector2(0,2) and SiegeLegionGeometry.overview_cell(1,Vector2(0,2))==Vector2(56,2))
	for seed_value in range(32):
		for seat in range(4):
			var previous:Array[String]=[]
			for wave in range(1,7):
				var choices:=SiegeLegionDraft.choices("random",seed_value,wave,seat)
				var unique:Dictionary={}
				for k in choices:unique[k]=true
				assert(choices.size()==5 and unique.size()==5 and choices.all(func(k):return k in SiegeLegionDraft.POOL))
				assert(choices.any(func(k):return k in SiegeLegionDraft.FRONTLINE) and choices.any(func(k):return k in SiegeLegionDraft.RANGED))
				assert(previous.is_empty() or not choices.all(func(k):return k in previous))
				previous=choices
	assert(SiegeLegionDraft.choices("free",32,1,0).size()==12 and SiegeLegionDraft.choices("free",32,6,3)==SiegeLegionDraft.POOL)
	var m:=SiegeLegionMatch.new(data,"random",812,6)
	var b:=m.boards[0] as SiegeLegionBoard;var mirror:=m.boards[1] as SiegeLegionBoard
	assert(b.choices_for(0)==mirror.choices_for(0) and b.owned_pads==mirror.owned_pads and b.extent==mirror.extent)
	assert(b.slot_at(0,b.owned_pads[1][0])==-1)
	var choices:=b.choices_for(0);var outside:=""
	for kind in SiegeLegionDraft.POOL:
		if kind not in choices:outside=kind;break
	assert(not action(m,0,"recruit",{"slot":0,"kind":outside}) and b.seat_gold[0]==600 and b.fighters.is_empty())
	assert(not action(m,0,"recruit",{"slot":999,"kind":choices[0]}) and b.seat_gold[0]==600)
	m.advance_tick()
	var first:Dictionary={}
	for seat in range(8):
		var own:=m.boards[m.team_of(seat)] as SiegeLegionBoard;var lane:=seat%4
		var pick:=own.choices_for(lane)
		assert(pick==b.choices_for(lane))
		var front:String=pick.filter(func(k):return k in SiegeLegionDraft.FRONTLINE)[0]
		var ranged:String=pick.filter(func(k):return k in SiegeLegionDraft.RANGED)[0]
		assert(action(m,seat,"recruit",{"slot":0,"kind":front}) and action(m,seat,"recruit",{"slot":10,"kind":ranged}))
		for slot in [20,30]:
			var cheapest:=String(pick[0])
			for kind in pick:
				if SiegeVanguardBoard.role_spec(kind).cost<SiegeVanguardBoard.role_spec(cheapest).cost:cheapest=kind
			if own.seat_gold[lane]>=int(SiegeVanguardBoard.role_spec(cheapest).cost)+60:assert(action(m,seat,"recruit",{"slot":slot,"kind":cheapest}))
		assert(action(m,seat,"worker"))
		assert(own.fighter_position(own.fighter_in_slot(lane,0))==Vector2(own.cell_for_slot(lane,0)))
		first[seat]=pick
		assert(action(m,seat,"ready"))
	var planned:=0;var sent:=false;var refreshed:=false
	for tick in range(30000):
		if m.finished:break
		if m.phase=="build" and b.wave>planned:
			planned=b.wave
			for seat in range(8):
				var own:=m.boards[m.team_of(seat)] as SiegeLegionBoard;var lane:=seat%4
				var pick:=own.choices_for(lane)
				assert(pick.size()==5)
				if planned==1:assert(not pick.all(func(k):return k in first[seat]));refreshed=true
				if seat==0 and m.embers[seat]>=110:sent=action(m,seat,"send",{"kind":"armor","gate":3}) or sent
				var cheapest:=String(pick[0])
				for kind in pick:
					if SiegeVanguardBoard.role_spec(kind).cost<SiegeVanguardBoard.role_spec(cheapest).cost:cheapest=kind
				for slot in [40,45,50,55]:
					if own.fighter_count(lane)<SiegeVanguardBoard.ROSTER_CAP and own.seat_gold[lane]>=int(SiegeVanguardBoard.role_spec(cheapest).cost) and own.fighter_in_slot(lane,slot).is_empty():assert(action(m,seat,"recruit",{"slot":slot,"kind":cheapest}))
				assert(action(m,seat,"ready"))
		m.advance_tick()
	assert(m.finished and refreshed and sent and b.fighter_hits>0 and mirror.fighter_hits>0 and m.result.arena=="legion-camps" and m.result.ruleset==SiegeLegionMatch.LEGION_RULESET and m.result.draft_policy=="random")
	assert(m.send_receipts[0].gate==3 and m.score(b)[0]==6 and m.score(mirror)[0]==6)
	var free:=SiegeLegionMatch.new(data,"free",812,6);var f:=free.boards[0] as SiegeLegionBoard
	assert(action(free,0,"recruit",{"slot":0,"kind":"runelord"}) and f.seat_gold[0]==400)
	assert(SiegeVanguardBoard.new(data,4).role_allowed("runelord")==false)
	print("LEGION_CAMPS PASS two 27x36 camps, four disjoint 13x13 squares each, 12 actual roles, paired seeded five choices every wave, free choice, paid pad builds, true eight-seat six-wave fight and target gate raid ",m.result)
	quit()
