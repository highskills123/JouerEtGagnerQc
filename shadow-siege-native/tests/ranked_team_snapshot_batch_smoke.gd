extends SceneTree
const Team=preload("res://pvp/ranked_team_match.gd")
func _initialize()->void:call_deferred("run")
func compare_frames(game:RefCounted)->void:
	var seats:Array[int]=[]
	for seat in range(game.team_size*2):seats.append(seat)
	var frames:Dictionary=game.states_for_seats(seats)
	assert(frames.size()==seats.size())
	for seat in seats:
		assert(frames[seat]==game.state_for(seat))
		for member in frames[seat].members:
			assert(member.has("build_ticks")== (int(member.team)==int(frames[seat].team) and member.phase=="build"))
	var unchanged:Dictionary=frames[1].duplicate(true)
	frames[0].members[1].phase="bogus";frames[0].team_scores[0][0]=999
	assert(frames[1]==unchanged and game.state_for(0).members[1].phase!="bogus")
	var subset:Array[int]=[1,1,-1,game.team_size*2]
	assert(game.states_for_seats(subset).size()==1)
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
	print("NATIVE_TEAM_SNAPSHOT_BATCH PASS exact per-seat states across both sizes, same-tick actions, combat/forfeit, independent snapshots and private allied countdown")
	quit()
