extends SceneTree
const TEAM=preload("res://pvp/ranked_team_match.gd")
const LADDER=preload("res://pvp/ranked_team_ladder.gd")
func _initialize()->void:call_deferred("run")
func team_draw(data:Dictionary,size:int)->RefCounted:
	var game=TEAM.new(data,size)
	for seat in range(size*2):game.forfeit_seat(seat)
	game.advance_tick()
	assert(game.finished and game.winner==-1)
	return game
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var solo_path:="user://history-index-solo.json"
	var solo:=SiegeRankedLadder.new(solo_path)
	var ids:Array=[]
	for i in range(16):ids.append(solo.register("Index Player %02d"%i).id)
	var a:=str(ids[0]);var b:=str(ids[1])
	var duel:=SiegeRankedDuel.new(data);duel.forfeit(1)
	var own_key:="a".repeat(32)
	var old_key:="b".repeat(32)
	var unrelated_key:="c".repeat(32)
	assert(not solo.record_match(own_key,a,b,duel).is_empty())
	assert(not solo.record_match(old_key,b,a,duel).is_empty())
	assert(not solo.record_match(unrelated_key,ids[14],ids[15],duel).is_empty())
	# Legacy migration still takes effect when an existing record changes.
	var migrated:=solo.matches.duplicate(true)
	migrated[old_key].erase("ordinal")
	assert(solo.persist(solo.players.duplicate(true),migrated))
	var expected:=solo.personal_history(a)
	assert(expected.rows.size()==1 and expected.legacy_count==1 and expected.arena_records.rows[0].wins==1 and expected.arena_records.rows[0].losses==1)
	# A wholly synthetic scaling fixture of unrelated records, copied from
	# the trusted isolated duel. It is not live match/account activity.
	var bulk:=solo.matches.duplicate(true)
	for i in range(1200):
		var row:Dictionary=bulk[unrelated_key].duplicate(true)
		row.ordinal=bulk.size()+1;bulk["%032x"%(i+1000)]=row
	assert(solo.persist(solo.players.duplicate(true),bulk))
	assert(solo.matches.size()==1203 and solo.history_index[a].size()==2 and solo.history_index[ids[14]].size()==1201)
	assert(solo.personal_history(a)==expected)
	var cold:=SiegeRankedLadder.new(solo_path)
	assert(cold.healthy and cold.personal_history(a)==expected and cold.history_index[a].size()==2)
	# Derived lookups must remain atomic if persistence fails.
	var failed:=cold.matches.duplicate(true);failed.erase(own_key)
	cold.path="user://directory-does-not-exist/fail.json"
	assert(not cold.persist(cold.players.duplicate(true),failed))
	assert(cold.personal_history(a)==expected and cold.history_index[a].size()==2)
	var scan_start:=Time.get_ticks_usec()
	var scanned:=0
	for i in range(500):
		for row in solo.matches.values():
			if row.a==a or row.b==a:scanned+=1
	var scan_us:=Time.get_ticks_usec()-scan_start
	var indexed_start:=Time.get_ticks_usec()
	var indexed:=0
	for i in range(500):indexed+=solo.history_index[a].size()
	var index_us:=Time.get_ticks_usec()-indexed_start
	assert(scanned==indexed and indexed==1000)
	print("HISTORY_INDEX_LOCAL_LOOKUP ",solo.matches.size()," entries, 500 repetitions scan_us=",scan_us," index_us=",index_us)
	# Compare identical sanitized endpoint payloads with a deliberate
	# full-key list emulating the old global scan (test store only).
	var own_keys:Array=solo.history_index[a]
	solo.history_index[a]=solo.matches.keys()
	var endpoint_start:=Time.get_ticks_usec()
	for i in range(80):assert(solo.personal_history(a)==expected)
	var old_endpoint_us:=Time.get_ticks_usec()-endpoint_start
	solo.history_index[a]=own_keys
	endpoint_start=Time.get_ticks_usec()
	for i in range(80):assert(solo.personal_history(a)==expected)
	var new_endpoint_us:=Time.get_ticks_usec()-endpoint_start
	print("HISTORY_SOLO_ENDPOINT_LOCAL ",solo.matches.size()," fixture matches, 80 identical reads old_us=",old_endpoint_us," indexed_us=",new_endpoint_us)

	var team_path:="user://history-index-teams.json"
	var teams=LADDER.new(solo,team_path)
	var two=team_draw(data,2);var four=team_draw(data,4)
	var key2:="d".repeat(32);var key4:="e".repeat(32)
	var unrelated2:="1".repeat(32);var unrelated4:="2".repeat(32)
	assert(not teams.record_match(key2,ids.slice(0,4),two).is_empty())
	assert(not teams.record_match(key4,ids.slice(0,8),four).is_empty())
	assert(not teams.record_match(unrelated2,ids.slice(8,12),two).is_empty())
	assert(not teams.record_match(unrelated4,ids.slice(8,16),four).is_empty())
	var own2:Dictionary=teams.personal_history(2,a);var own4:Dictionary=teams.personal_history(4,a)
	assert(own2.rows.size()==1 and own4.rows.size()==1 and own2.team_size==2 and own4.team_size==4)
	var all:Dictionary=teams.matches.duplicate(true)
	for i in range(800):
		var row:Dictionary=all[unrelated2 if i%2==0 else unrelated4].duplicate(true)
		row.ordinal=all.size()+1;all["%032x"%(i+5000)]=row
	assert(teams.persist(teams.modes.duplicate(true),all))
	assert(teams.matches.size()==804 and teams.history_index["2"][a].size()==1 and teams.history_index["4"][a].size()==1)
	assert(teams.history_index["2"][ids[8]].size()==401 and teams.history_index["4"][ids[8]].size()==401)
	assert(teams.personal_history(2,a)==own2 and teams.personal_history(4,a)==own4)
	var own_keys2:Array=teams.history_index["2"][a]
	var own_keys4:Array=teams.history_index["4"][a]
	teams.history_index["2"][a]=teams.matches.keys();teams.history_index["4"][a]=teams.matches.keys()
	endpoint_start=Time.get_ticks_usec()
	for i in range(40):
		assert(teams.personal_history(2,a)==own2 and teams.personal_history(4,a)==own4)
	old_endpoint_us=Time.get_ticks_usec()-endpoint_start
	teams.history_index["2"][a]=own_keys2;teams.history_index["4"][a]=own_keys4
	endpoint_start=Time.get_ticks_usec()
	for i in range(40):
		assert(teams.personal_history(2,a)==own2 and teams.personal_history(4,a)==own4)
	new_endpoint_us=Time.get_ticks_usec()-endpoint_start
	print("HISTORY_TEAM_ENDPOINT_LOCAL ",teams.matches.size()," fixture matches, 80 identical mode reads old_us=",old_endpoint_us," indexed_us=",new_endpoint_us)
	var reopen=LADDER.new(solo,team_path)
	assert(reopen.healthy and reopen.personal_history(2,a)==own2 and reopen.personal_history(4,a)==own4)
	var legacy:Dictionary=reopen.matches.duplicate(true);legacy[key2].erase("ordinal")
	assert(reopen.persist(reopen.modes.duplicate(true),legacy))
	assert(reopen.personal_history(2,a).legacy_count==1 and reopen.personal_history(2,a).rows.is_empty() and reopen.personal_history(4,a)==own4)
	var before=reopen.personal_history(2,a)
	reopen.path="user://directory-does-not-exist/team-fail.json"
	var team_failed:=legacy.duplicate(true)
	team_failed.erase(key2)
	assert(not reopen.persist(reopen.modes.duplicate(true),team_failed))
	assert(reopen.personal_history(2,a)==before and reopen.history_index["2"][a].size()==1)
	for payload in [expected,own2,own4]:
		var serialized:=JSON.stringify(payload)
		for id in ids:assert(str(id) not in serialized)
		assert("ordinal" not in serialized and "token_hash" not in serialized)
	print("NATIVE_RANKED_HISTORY_INDEX PASS exact own history, 1v1/2v2/4v4 separation, synthetic unrelated scaling fixture, old records, atomic failed persistence, reload and privacy")
	quit()
