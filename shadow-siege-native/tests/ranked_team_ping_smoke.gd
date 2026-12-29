extends SceneTree
func _initialize()->void:call_deferred("run")
func check(size:int,data:Dictionary)->void:
	var game:=SiegeRankedTeamMatch.new(data,size)
	var board:=game.board_for(0)
	var before:=game.team_score(0);var gold:=board.gold
	var first:=game.submit(0,{"op":"ping","seq":0,"kind":"gate_a"})
	assert(first.ok and first.ping.seat==0 and game.next_sequence(0)==1)
	assert(board.gold==gold and game.team_score(0)==before)
	for seat in range(size):assert(game.state_for(seat).team_pings==[first.ping])
	for seat in range(size,size*2):assert(not game.state_for(seat).has("team_pings"))
	for seat in range(size):assert(SiegeRankedArena.active_team_ping(game.state_for(seat))==first.ping)
	for seat in range(size,size*2):assert(SiegeRankedArena.active_team_ping(game.state_for(seat)).is_empty())
	var bad:=game.state_for(size)
	bad["team_pings"]=[first.ping.duplicate()]
	assert(SiegeRankedArena.active_team_ping(bad).is_empty())
	var stale:=game.state_for(0);stale.tick=int(first.ping.tick)+SiegeRankedTeamMatch.PING_LIFETIME
	assert(SiegeRankedArena.active_team_ping(stale).is_empty())
	stale.tick=int(first.ping.tick)-1
	assert(SiegeRankedArena.active_team_ping(stale).is_empty())

	assert(not game.submit(0,{"op":"ping","seq":0,"kind":"gate_b"}).ok)
	assert(not game.submit(0,{"op":"ping","seq":1,"kind":"gate_b"}).ok)
	assert(not game.submit(1,{"op":"ping","seq":0,"kind":"free text"}).ok)
	assert(not game.submit(1,{"op":"ping","seq":1,"kind":"gate_b","seat":size}).ok)
	assert(game.submit(size,{"op":"ping","seq":0,"kind":"need_aid"}).ok)
	assert(game.state_for(size+1).team_pings[0].seat==size and game.state_for(1).team_pings[0].seat==0)
	var row:Dictionary=game.state_for(1).team_pings[0];row.kind="tamper"
	assert(game.state_for(0).team_pings[0].kind=="gate_a")
	for i in range(SiegeRankedTeamMatch.PING_LIFETIME):game.advance_tick()
	assert(not game.state_for(0).has("team_pings") and SiegeRankedArena.active_team_ping(game.state_for(0)).is_empty())
	assert(not game.submit(0,{"op":"ping","seq":2,"kind":"nice_defense"}).ok)
	for i in range(SiegeRankedTeamMatch.PING_INTERVAL-SiegeRankedTeamMatch.PING_LIFETIME):game.advance_tick()
	assert(game.submit(0,{"op":"ping","seq":3,"kind":"nice_defense"}).ok)
	assert(game.state_for(1).team_pings[0].kind=="nice_defense")
	game.forfeit_seat(0)
	assert(not game.state_for(1).has("team_pings"))
	assert(not game.submit(0,{"op":"ping","seq":4,"kind":"gate_b"}).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [2,4]:check(size,data)
	print("NATIVE_TEAM_PING PASS fixed enum, same action sequence, rate limit, no opposing team disclosure, independent snapshots, expiry and forfeit, no gold or score mutation")
	quit()
