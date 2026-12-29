extends SceneTree
const TeamMatch=preload("res://pvp/ranked_team_match.gd")
func _initialize()->void:call_deferred("run")
func play(size:int,catalog:Dictionary)->void:
	var match_core=TeamMatch.new(catalog,size)
	assert(match_core.lanes.size()==size and match_core.state_for(-1).is_empty() and match_core.state_for(size*2).is_empty())
	for seat in range(size*2):
		var s:Dictionary=match_core.state_for(seat)
		assert(s.seat==seat and s.team==(0 if seat<size else 1) and s.team_size==size and s.gold==720 and s.lives==10 and s.members.size()==size*2)
		assert(s.team_scores==[[0,size*10,0],[0,size*10,0]])
		assert(s.members[seat].keys().size()==6 and s.members[seat].build_ticks==900)
		for member in s.members:
			assert(not member.has("gold") and not member.has("towers"))
			assert(member.has("build_ticks")== (int(member.team)==int(s.team)))
		assert(not match_core.submit(seat,{"seq":0,"op":"place","kind":"spirit","x":1,"y":3,"seat":(seat+1)%(size*2)}).ok)
		assert(not match_core.submit(seat,{"seq":0,"op":"score","score":999}).ok)
	# Actual legal formation on every allied board; opponent has no towers.
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		for seat in range(size):
			var seq:int=match_core.next_sequence(seat)
			var cmd:Dictionary={"seq":seq,"op":"place","kind":"spirit","x":cell.x,"y":cell.y}
			if match_core.submit(seat,cmd).ok:assert(not match_core.submit(seat,cmd).ok)
		match_core.advance_tick()
	for seat in range(size):
		assert(match_core.board_for(seat).towers.size()>=4)
		assert(match_core.board_for(seat+size).towers.is_empty() and match_core.board_for(seat+size).gold==720)
	for seat in range(size*2):assert(match_core.submit(seat,{"seq":match_core.next_sequence(seat),"op":"ready"}).ok)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		match_core.advance_tick()
		if match_core.finished:break
	assert(match_core.finished and match_core.winner==0 and match_core.result.team_scores==[match_core.team_score(0),match_core.team_score(1)])
	assert(match_core.result.team_scores[0][0]>match_core.result.team_scores[1][0])
	for team in range(2):
		var total:Array[int]=[0,0,0]
		for seat in range(team*size,(team+1)*size):
			var own:Array=match_core.seat_score(seat)
			for i in range(3):total[i]+=int(own[i])
		assert(total==match_core.result.team_scores[team])
	assert(not match_core.submit(0,{"seq":match_core.next_sequence(0),"op":"ready"}).ok)
	print("TEAM_ACTUAL ",size,"v",size," ",match_core.result)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	play(2,data);play(4,data)
	var abandoned=TeamMatch.new(data,2)
	assert(abandoned.submit(1,{"seq":0,"op":"place","kind":"spirit","x":1,"y":3}).ok)
	abandoned.forfeit_seat(0)
	assert(abandoned.seat_score(0)==[0,0,0] and abandoned.board_for(0).lives==0 and abandoned.state_for(0).forfeited and abandoned.state_for(0).score==[0,0,0] and not abandoned.finished)
	assert(not abandoned.submit(0,{"seq":0,"op":"ready"}).ok and abandoned.submit(2,{"seq":0,"op":"ready"}).ok)
	assert(abandoned.board_for(1).towers.size()==1 and abandoned.board_for(2).phase=="wave")
	for i in range(SiegeRankedDuel.MAX_TICKS):
		abandoned.advance_tick()
		if abandoned.finished:break
	assert(abandoned.finished and abandoned.result.forfeited_seats==[0])
	var tied=TeamMatch.new(data,2)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		tied.advance_tick()
		if tied.finished:break
	assert(tied.finished and tied.winner==-1 and tied.team_score(0)==tied.team_score(1))
	print("NATIVE_RANKED_TEAM_MATCH PASS real 4/8 boards, identical kits, legal isolated actions, authoritative team aggregation, individual abandonment and genuine draw")
	quit()
