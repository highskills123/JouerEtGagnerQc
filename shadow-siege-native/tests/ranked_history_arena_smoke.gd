extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var store:=SiegeRankedLadder.new("user://history-arena.json")
	var a:=store.register("Arena History A")
	var b:=store.register("Arena History B")
	# Real authoritative terminal results, not caller-supplied arena labels.
	var base:=SiegeRankedDuel.new(data);base.forfeit(1)
	var moon:=SiegeRankedDuel.new(data,SiegeRankedDuel.MOONBRIDGE_RULESET)
	for seat in range(2):assert(moon.submit(seat,{"seq":0,"op":"ready"}).ok)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		moon.advance_tick()
		if moon.finished:break
	assert(moon.finished and moon.result.ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET)
	assert(not store.record_match("a".repeat(32),a.id,b.id,base).is_empty())
	assert(not store.record_match("b".repeat(32),a.id,b.id,moon).is_empty())
	var older:=store.matches.duplicate(true)
	older["a".repeat(32)].result.erase("ruleset")
	assert(store.persist(store.players.duplicate(true),older))
	var reopened:=SiegeRankedLadder.new("user://history-arena.json")
	var ah:=reopened.personal_history(a.id);var bh:=reopened.personal_history(b.id)
	assert(ah.rows.size()==2 and bh.rows.size()==2)
	assert(ah.rows[0].arena=="Moonbridge" and bh.rows[0].arena=="Moonbridge" and ah.rows[1].arena=="" and bh.rows[1].arena=="")
	assert(not ah.rows[0].has("match_id") and not ah.rows[0].has("id") and not ah.rows[0].has("token_hash"))
	assert(reopened.public_profile(a.id).rating==store.public_profile(a.id).rating)
	print("NATIVE_HISTORY_ARENA PASS actual duel ruleset persisted for both seats, unknown older map not invented, private projection and Elo unchanged")
	quit()
