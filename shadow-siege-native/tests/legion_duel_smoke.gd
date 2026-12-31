extends SceneTree
func _initialize()->void:call_deferred("run")
func command(m:SiegeLegionMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var p:=extra.duplicate();p.op=op;p.seq=m.next_seq[seat];return bool(m.submit(seat,p).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeLegionMatch.new(data,"free",123,30,1)
	var b:=m.boards[0] as SiegeLegionBoard;var rival:=m.boards[1] as SiegeLegionBoard
	assert(m.team_size==1 and b.team_size==1 and m.next_seq.size()==2 and b.seat_gold.size()==1)
	assert(b.extent==Vector2i(13,23) and b.routes.size()==1 and b.shrine==Vector2i(6,21) and b.max_lives==320)
	var previous:=Vector2(-99,-99);var seen:Dictionary={}
	for p in b.routes[0]:
		assert(Rect2i(Vector2i.ZERO,b.extent).has_point(Vector2i(p)) and not seen.has(p))
		if not seen.is_empty():assert(previous.distance_to(p)==1.0)
		seen[p]=true;previous=p
	for pad in b.owned_pads[0]:assert(not b.path_cells.has(pad) and SiegeLegionGeometry.sector(0).has_point(pad))
	assert(b.choices_for(0).size()==12 and b.choices_for(0)==rival.choices_for(0))
	for seat in range(2):
		for pair in [[10,"bulwark"],[20,"ranger"],[30,"arcanist"],[40,"vanguard"]]:assert(command(m,seat,"recruit",{"slot":pair[0],"kind":pair[1]}))
		assert(command(m,seat,"worker") and command(m,seat,"ready"))
	var planned:=0;var paid_send:=false
	for tick in range(70000):
		if m.finished:break
		if m.phase=="build" and b.wave>planned:
			planned=b.wave
			for seat in range(2):
				var own:=m.boards[seat] as SiegeLegionBoard;var actions:=0
				if seat==0 and m.embers[seat]>=110:
					assert(not command(m,seat,"send",{"kind":"armor","gate":1}))
					assert(command(m,seat,"send",{"kind":"armor","gate":0}));paid_send=true;actions+=2
				for pad in [45,55,60,65]:
					if actions>=4:break
					if own.fighter_count(0)<8 and own.seat_gold[0]>=100 and own.fighter_in_slot(0,pad).is_empty() and command(m,seat,"recruit",{"slot":pad,"kind":"vanguard"}):actions+=1
				for unit in own.fighters:
					if actions>=4:break
					var price:=own.upgrade_price_fighter(0,int(unit.pad))
					if price>0 and own.seat_gold[0]>=price and command(m,seat,"forge",{"slot":int(unit.pad)}):actions+=1
				assert(command(m,seat,"ready"))
		m.advance_tick()
	assert(m.finished and b.wave==30 and rival.wave==30 and paid_send and m.result.arena=="legion-duel" and m.result.team_size==1)
	var random:=SiegeLegionMatch.new(data,"random",777,6,1)
	var left:=random.boards[0] as SiegeLegionBoard;var right:=random.boards[1] as SiegeLegionBoard
	assert(left.choices_for(0).size()==5 and left.choices_for(0)==right.choices_for(0) and random.valid_seat(1) and not random.valid_seat(2))
	var old:=left.choices_for(0);assert(command(random,0,"ready") and command(random,1,"ready"))
	for i in range(8000):
		random.advance_tick()
		if random.phase=="build" or random.finished:break
	assert(left.wave==1 and old!=left.choices_for(0))
	print("LEGION_DUEL PASS independent 1v1 square and King corridor; genuine paid sends, 30 full waves and same Random5 per opposing seat; no UI/network claim")
	quit()
