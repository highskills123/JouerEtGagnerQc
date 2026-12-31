extends SceneTree
func _initialize()->void:call_deferred("run")
func command(m:SiegeLegionMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var packet:=extra.duplicate();packet.op=op;packet.seq=m.next_seq[seat]
	return bool(m.submit(seat,packet).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var full:=SiegeLegionMatch.new(data,"free",612);var left:=full.boards[0] as SiegeLegionBoard;var right:=full.boards[1] as SiegeLegionBoard
	assert(full.round_count==30 and left.map.waveQueues.size()==30 and full.tick_limit()==3600*30)
	assert(SiegeLegionDraft.choices("random",612,30,0).size()==5)
	for n in range(1,31):
		var per_lane:=SiegeLegionBoard.base_wave(n)
		assert(not per_lane.is_empty() and left.map.waveQueues[n-1].size()==per_lane.size()*4 and left.map.waveQueues[n-1].size()<=56)
		if n>=10 and n%5==0:assert(per_lane.any(func(k):return k in SiegeLegionBoard.CHAMPIONS))
	assert(command(full,0,"worker") and full.ember_rate(0)==5 and full.ember_rate(1)==2)
	for i in range(600):full.advance_tick()
	assert(full.phase=="build" and full.embers[0]==100 and full.embers[1]==40 and full.embers[4]==40)
	assert(command(full,0,"king_upgrade",{"kind":"attack"}))
	assert(full.embers[0]==0 and full.income_rates[0]>0 and left.king_upgrades.attack==1 and right.king_upgrades.attack==0)
	assert(not command(full,0,"king_upgrade",{"kind":"health"}) and left.max_lives==800)
	# No artificial enemy injection: let a real wave go unopposed to the
	# Common Corridor and King, then verify both directions of actual combat.
	assert(left.begin_wave())
	var reached:=false;var held:=false
	for tick in range(10000):
		left.step(1.0/30.0)
		for e in left.enemies:
			if left.at_king(e):
				reached=true
				if left.path_speed_multiplier(e)==0.0:held=true
		if left.king_attacks>0 and left.king_damage_taken>0 and held:break
	assert(reached and held and left.king_attacks>0 and left.king_damage_taken>0 and left.lives<left.max_lives)
	assert(left.king_attackers.size()>0 and left.routes[0][-1]==Vector2(13,34))
	# A new actual long match uses a balanced Free Pick composition and
	# purchases from the real shared economy. Don't script enemy HP/kills.
	var m:=SiegeLegionMatch.new(data,"free",123)
	var b:=m.boards[0] as SiegeLegionBoard;var rival:=m.boards[1] as SiegeLegionBoard
	for seat in range(8):
		for pair in [[10,"bulwark"],[20,"ranger"],[30,"arcanist"],[40,"vanguard"]]:assert(command(m,seat,"recruit",{"slot":pair[0],"kind":pair[1]}))
		assert(command(m,seat,"worker") and command(m,seat,"ready"))
	var planned:=0;var late_send:=false;var sent_count:=0;var all_genuine:=false
	for tick in range(70000):
		if m.finished:all_genuine=true;break
		if m.phase=="build" and b.wave>planned:
			planned=b.wave
			for seat in range(8):
				var own:=m.boards[m.team_of(seat)] as SiegeLegionBoard;var local:=seat%4;var actions:=0
				if seat==0 and m.embers[seat]>=110:
					assert(m.wars_view(seat).available)
					if command(m,seat,"send",{"kind":"armor","gate":3}):
						sent_count+=1;actions+=1
						if planned>=6:late_send=true
				for slot in [5,15,25,35]:
					if actions>=4:break
					if own.fighter_count(local)<8 and own.seat_gold[local]>=100 and own.fighter_in_slot(local,slot).is_empty() and command(m,seat,"recruit",{"slot":slot,"kind":"vanguard"}):actions+=1
				for unit in own.fighters:
					if actions>=4:break
					if int(unit.owner)!=local:continue
					var price:=own.upgrade_price_fighter(local,int(unit.pad))
					if price>0 and own.seat_gold[local]>=price and command(m,seat,"forge",{"slot":int(unit.pad)}):actions+=1
				assert(command(m,seat,"ready"))
		m.advance_tick()
	assert(late_send and sent_count>0 and b.wave>=8 and rival.wave>=8 and all_genuine and m.finished)
	assert(m.result.rounds==30 and m.result.ruleset==SiegeLegionMatch.LEGION_RULESET)
	print("LEGION_KING_LUMBER PASS 30 authored waves; actual 20s lumber 100 vs 40, paid shared King upgrade, real attackers stop and strike/are struck, genuine late-wave send and terminal game ",m.result)
	quit()
