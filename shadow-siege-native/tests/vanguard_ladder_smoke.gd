extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var identity := SiegeRankedLadder.new("user://vg-ranking-identities.json")
	var ids: Array[String] = []
	for i in range(8):
		var registered := identity.register("Rank Fighter %d" % i)
		assert(not registered.is_empty())
		ids.append(registered.id)
	var catalog_before := JSON.stringify(data)
	var identity_before := JSON.stringify(identity.players)
	var store := SiegeVanguardLadder.new(identity, "user://vg-ranking.json")
	assert(store.healthy and store.profile(1, ids[0]).rating == 1000 and store.leaderboard(1).is_empty())
	for size in [1, 2, 4]:
		var game := SiegeVanguardMatch.new(data, size)
		var group := ids.slice(0, size * 2)
		var mid := "%032x" % size
		assert(store.record_match(mid, group, game).is_empty())
		for seat in range(size * 2):
			assert(game.submit(seat, {"seq": 0, "op": "recruit", "slot": 6, "kind": "bulwark"}).ok)
			assert(game.submit(seat, {"seq": 1, "op": "ready"}).ok)
		game.advance_tick()
		assert(game.phase == "wave")
		for tick in range(300): game.advance_tick()
		for seat in range(size, size * 2): game.forfeit(seat)
		game.advance_tick()
		assert(game.finished and game.winner == 0 and game.result.reason == "team_forfeit")
		var invalid := group.duplicate()
		invalid[1] = invalid[0]
		assert(store.record_match(mid, invalid, game).is_empty())
		var changes := store.record_match(mid, group, game)
		assert(changes.size() == size * 2)
		for seat in range(size * 2):
			assert(changes[seat] == (16 if seat < size else -16))
			assert(store.profile(size, group[seat]).rating == 1000 + changes[seat])
		assert(store.record_match(mid, group, game).is_empty())
		assert(store.leaderboard(size).size() == size * 2 and store.leaderboard(size)[0].rating == 1016)
		assert(store.profile(size, ids[0]).wins == 1)
		assert(store.leaderboard(size)[0].has("position") and not store.leaderboard(size)[0].has("token_hash"))
	# A genuine opposed battle outcome, not just a disconnect.
	var duel := SiegeVanguardMatch.new(data, 1, SiegeVanguardBoard.PORTRAIT_DUEL)
	for pair in [[6,"bulwark"], [8,"ranger"], [10,"arcanist"], [12,"vanguard"]]:
		assert(duel.submit(0, {"seq":duel.next_seq[0],"op":"recruit","slot":pair[0],"kind":pair[1]}).ok)
	for i in range(7):
		for seat in range(2):
			assert(duel.submit(seat, {"seq":duel.next_seq[seat],"op":"ready"}).ok)
		duel.advance_tick()
		while duel.phase == "wave" and not duel.finished: duel.advance_tick()
		if duel.finished: break
	assert(duel.finished and duel.winner == 0 and duel.result.reason == "battle_complete")
	var changes := store.record_match("%032x" % 7, ids.slice(0,2), duel)
	assert(changes.size() == 2 and changes[0] == 15 and changes[1] == -15)
	var failed := SiegeVanguardLadder.new(identity, "user://missing-parent/vg.json")
	assert(failed.record_match("%032x" % 8, ids.slice(0,2), duel).is_empty() and failed.ledger.is_empty())
	var reloaded := SiegeVanguardLadder.new(identity, store.path)
	assert(reloaded.healthy and reloaded.ledger.size() == 4 and reloaded.modes == store.modes)
	var history:=reloaded.personal_history(1,ids[0])
	assert(history.size()==2 and history[0].outcome=="win" and history[0].variant==SiegeVanguardBoard.PORTRAIT_DUEL and history[0].delta==15 and history[0].rating_after==1031 and history[1].reason=="team_forfeit")
	assert(reloaded.personal_history(2,ids[0]).size()==1 and reloaded.personal_history(4,ids[0]).size()==1 and reloaded.personal_history(1,ids[7]).is_empty())
	var loss:=reloaded.personal_history(1,ids[1])
	assert(loss[0].outcome=="loss" and loss[0].delta==-15 and loss[0].own_score==history[0].rival_score)
	history[0].delta=999
	assert(reloaded.personal_history(1,ids[0])[0].delta==15)
	assert(reloaded.profile(1, ids[0]).rating == 1031 and reloaded.profile(2, ids[0]).rating == 1016 and reloaded.profile(4, ids[0]).rating == 1016)
	assert(JSON.stringify(identity.players) == identity_before and identity.matches.is_empty() and JSON.stringify(data) == catalog_before)
	var invalid_file := "user://vg-ranking-broken.json"
	var f := FileAccess.open(invalid_file, FileAccess.WRITE)
	var wrong := store.ledger.duplicate(true)
	wrong[1].winner = 1
	f.store_string(JSON.stringify({"schema": 1, "season": store.SEASON, "ledger": wrong}))
	f.close()
	var broken := SiegeVanguardLadder.new(identity, invalid_file)
	assert(not broken.healthy and broken.profile(2, ids[0]).is_empty())
	print("VANGUARD_LADDER PASS separate 1v1/2v2/4v4, real simulation battle and forfeits, exact zero-sum Elo, authenticated ids, duplicate and corrupted ledger rejection, replay integrity")
	quit()
