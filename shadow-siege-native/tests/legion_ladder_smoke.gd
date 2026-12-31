extends SceneTree
func _initialize()->void:call_deferred("run")
func cmd(m:SiegeLegionMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var command:=extra.duplicate();command.op=op;command.seq=m.next_seq[seat];return bool(m.submit(seat,command).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var identity:=SiegeRankedLadder.new("user://legion-rank-identities.json");var ids:Array[String]=[]
	for i in range(8):
		var r:=identity.register("Legion Rank %d"%i);assert(not r.is_empty());ids.append(r.id)
	var original:=JSON.stringify(identity.players)
	var store:=SiegeLegionLadder.new(identity,"user://legion-rank-season.json")
	assert(store.healthy and store.profile(1,"free",ids[0]).rating==1000 and store.leaderboard(1,"free").is_empty())
	var quick:=SiegeLegionMatch.new(data,"free",7,6,1);assert(not quick.authorize_ranked())
	var private_match:=SiegeLegionMatch.new(data,"free",9,30,1);private_match.forfeit(1);private_match.advance_tick()
	assert(private_match.finished and store.record_match("%032x"%1,ids.slice(0,2),private_match).is_empty())
	var m:=SiegeLegionMatch.new(data,"free",123,30,1);assert(m.authorize_ranked())
	assert(store.record_match("%032x"%2,ids.slice(0,2),m).is_empty())
	for seat in range(2):
		for pair in [[10,"bulwark"],[20,"ranger"],[30,"arcanist"],[40,"vanguard"]]:assert(cmd(m,seat,"recruit",{"slot":pair[0],"kind":pair[1]}))
		assert(cmd(m,seat,"worker") and cmd(m,seat,"ready"))
	var planned:=0;var paid:=false
	for tick in range(70000):
		if m.finished:break
		if m.phase=="build" and m.boards[0].wave>planned:
			planned=m.boards[0].wave
			for seat in range(2):
				var own:=m.boards[seat] as SiegeLegionBoard;var actions:=0
				if seat==0 and m.embers[seat]>=110:assert(cmd(m,seat,"send",{"kind":"armor","gate":0}));paid=true;actions+=1
				for pad in [45,55,60,65]:
					if actions>=4:break
					if own.fighter_count(0)<8 and own.seat_gold[0]>=100 and own.fighter_in_slot(0,pad).is_empty() and cmd(m,seat,"recruit",{"slot":pad,"kind":"vanguard"}):actions+=1
				for unit in own.fighters:
					if actions>=4:break
					var price:=own.upgrade_price_fighter(0,int(unit.pad))
					if price>0 and own.seat_gold[0]>=price and cmd(m,seat,"forge",{"slot":int(unit.pad)}):actions+=1
				assert(cmd(m,seat,"ready"))
		m.advance_tick()
	assert(m.finished and paid and m.boards[0].wave==30 and m.boards[1].wave==30)
	assert(store.record_match("%032x"%2,[ids[0],ids[0]],m).is_empty())
	var delta:=store.record_match("%032x"%2,ids.slice(0,2),m)
	assert(delta.size()==2 and delta[0]+delta[1]==0 and store.record_match("%032x"%2,ids.slice(0,2),m).is_empty())
	assert(store.profile(1,"free",ids[0]).rating==1000+delta[0] and store.profile(1,"random",ids[0]).rating==1000)
	# Actual eight-seat ranked match begins and resolved by genuine team
	# forfeiture. A winning-side abandoner cannot profit from allies.
	var team:=SiegeLegionMatch.new(data,"random",44,30,4);assert(team.authorize_ranked())
	for seat in range(8):
		var kind:String=(team.boards[team.team_of(seat)] as SiegeLegionBoard).choices_for(seat%4)[0]
		assert(cmd(team,seat,"recruit",{"slot":10,"kind":kind}) and cmd(team,seat,"ready"))
	team.advance_tick();assert(team.phase=="wave")
	for tick in range(90):team.advance_tick()
	team.forfeit(0)
	for seat in range(4,8):team.forfeit(seat)
	team.advance_tick();assert(team.finished and team.winner==0 and team.result.reason=="team_forfeit")
	var changes:=store.record_match("%032x"%3,ids,team)
	assert(changes.size()==8 and changes[0]==-16 and changes[1]==16 and changes[4]==-16 and store.profile(4,"random",ids[0]).losses==1)
	assert(store.profile(4,"free",ids[1]).rating==1000 and store.profile(1,"free",ids[1]).rating==1000+delta[1])
	var replay:=SiegeLegionLadder.new(identity,store.path)
	assert(replay.healthy and replay.modes==store.modes and replay.ledger.size()==2 and replay.personal_history(4,"random",ids[0])[0].outcome=="abandoned")
	assert(replay.leaderboard(4,"random")[0].rating==1016 and not replay.leaderboard(4,"random")[0].has("token_hash") and JSON.stringify(identity.players)==original)
	var missing:=SiegeLegionLadder.new(identity,"user://missing-folder/legion.json")
	assert(missing.record_match("%032x"%4,ids,team).is_empty() and missing.ledger.is_empty())
	var corrupt:=FileAccess.open("user://corrupt-legion-ledger.json",FileAccess.WRITE);corrupt.store_string("{invalid");corrupt.close()
	var damaged:=SiegeLegionLadder.new(identity,"user://corrupt-legion-ledger.json")
	assert(not damaged.healthy and damaged.record_match("%032x"%5,ids,team).is_empty() and FileAccess.get_file_as_string(damaged.path)=="{invalid")
	print("LEGION_LADDER PASS actual full-30 duel, 4v4 team forfeit, separate Random/Free pools, abandon penalty, no private/quick RP, reload and corruption safety")
	quit()
