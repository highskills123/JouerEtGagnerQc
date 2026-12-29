extends SceneTree
const Team=preload("res://pvp/ranked_team_match.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [2,4]:
		var match_core:=Team.new(data,size)
		for seat in range(size*2):
			assert(match_core.state_for(seat).build_ticks==900)
			assert(match_core.board_for(seat).gold==720)
		# READY is still immediate, and does not alter teammates' clocks.
		assert(match_core.submit(0,{"seq":0,"op":"ready"}).ok)
		assert(match_core.board_for(0).phase=="wave")
		for i in range(SiegeRankedDuel.BUILD_TICKS):
			match_core.advance_tick()
		for seat in range(1,size*2):
			assert(match_core.board_for(seat).phase=="build")
			assert(match_core.state_for(seat).build_ticks==360)
		assert(match_core.submit(1,{"seq":0,"op":"place","kind":"spirit","x":1,"y":3}).ok)
		for i in range(359):match_core.advance_tick()
		assert(match_core.board_for(1).phase=="build" and match_core.state_for(1).build_ticks==1)
		match_core.advance_tick()
		for seat in range(1,size*2):assert(match_core.board_for(seat).phase=="wave")
		# Later preparation stays the existing 18s; no extension each wave.
		for i in range(1500):
			match_core.advance_tick()
			if match_core.board_for(1).phase=="build":break
		assert(match_core.board_for(1).phase=="build" and match_core.board_for(1).wave==1)
		assert(match_core.state_for(1).build_ticks==SiegeRankedDuel.BUILD_TICKS)
	var solo:=SiegeRankedDuel.new(data)
	assert(solo.build_left==[540,540])
	print("NATIVE_TEAM_OPENING PASS equal 30s starting preparation in both sizes, early ready, legal late placement, hard expiry, 18s later/solo unchanged")
	quit()
