extends SceneTree
const Team=preload("res://pvp/ranked_team_match.gd")
func _initialize()->void:call_deferred("run")
func reference_public(game:RefCounted,team:int)->Dictionary:
	var members:Array[Dictionary]=[]
	for i in range(game.team_size*2):
		var summary:Dictionary=game.member_summary(i)
		if game.team_of(i)==team and summary.phase=="build":
			summary["build_ticks"]=game.lanes[i%game.team_size].build_left[game.team_of(i)]
		members.append(summary)
	return {"team_scores":[game.team_score(0),game.team_score(1)],"team_combat_ticks":[game.team_combat_ticks(0),game.team_combat_ticks(1)],"members":members}
func compare_frames(game:RefCounted)->void:
	var seats:Array[int]=[]
	for seat in range(game.team_size*2):seats.append(seat)
	var frames:Dictionary=game.states_for_seats(seats)
	assert(frames.size()==seats.size())
	var base:Dictionary=game.shared_team_base()
	for team in [0,1]:assert(game.shared_team_state(team,base)==reference_public(game,team))
	for seat in seats:
		assert(frames[seat]==game.state_for(seat))
		var expected:=reference_public(game,game.team_of(seat))
		assert(frames[seat].team_scores==expected.team_scores and frames[seat].team_combat_ticks==expected.team_combat_ticks and frames[seat].members==expected.members)
		assert(frames[seat].score==game.seat_score(seat) and frames[seat].opponent_score==game.seat_score((seat+game.team_size)%(game.team_size*2)))
		for member in frames[seat].members:
			assert(member.has("build_ticks")== (int(member.team)==int(frames[seat].team) and member.phase=="build"))
	var unchanged:Dictionary=frames[1].duplicate(true)
	frames[0].members[1].phase="bogus";frames[0].team_scores[0][0]=999;frames[0].score[0]=888;frames[0].opponent_score[0]=777
	assert(frames[0].members[0].score[0]!=888 and frames[0].members[game.team_size].score[0]!=777)
	assert(frames[1]==unchanged and game.state_for(0).members[1].phase!="bogus")
	var subset:Array[int]=[1,1,-1,game.team_size*2]
	assert(game.states_for_seats(subset).size()==1)
func benchmark(game:RefCounted)->void:
	var samples_old:Array[float]=[];var samples_new:Array[float]=[]
	for r in range(5):
		var start:=Time.get_ticks_usec()
		for i in range(1500):
			reference_public(game,0);reference_public(game,1)
		samples_old.append(float(Time.get_ticks_usec()-start)/1000.0)
		start=Time.get_ticks_usec()
		for i in range(1500):
			var base:Dictionary=game.shared_team_base()
			game.shared_team_state(0,base);game.shared_team_state(1,base)
		samples_new.append(float(Time.get_ticks_usec()-start)/1000.0)
	samples_old.sort();samples_new.sort()
	print("NATIVE_TEAM_SNAPSHOT_PUBLIC_MEDIAN_MS ",samples_old[2]," -> ",samples_new[2]," (1500 two-team projections)")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [2,4]:
		var game:=Team.new(data,size)
		compare_frames(game)
		# New snapshot after a same-tick legal action must reflect it, not a stale cache.
		assert(game.submit(0,{"seq":0,"op":"place","kind":"spirit","x":1,"y":3}).ok)
		compare_frames(game)
		assert(game.submit(0,{"seq":1,"op":"ready"}).ok)
		for i in range(140):game.advance_tick()
		compare_frames(game)
		game.forfeit_seat(1);compare_frames(game)
		if size==4:benchmark(game)
	print("NATIVE_TEAM_SNAPSHOT_BATCH PASS exact per-seat states across both sizes, same-tick actions, combat/forfeit, independent snapshots and private allied countdown")
	quit()
