extends SceneTree
const TeamMatch=preload("res://pvp/ranked_team_match.gd")
const TeamLadder=preload("res://pvp/ranked_team_ladder.gd")
func _initialize()->void:call_deferred("run")
func actual_match(size:int,data:Dictionary)->RefCounted:
	var game=TeamMatch.new(data,size)
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		for seat in range(size):game.submit(seat,{"seq":game.next_sequence(seat),"op":"place","kind":"spirit","x":cell.x,"y":cell.y})
		game.advance_tick()
	for seat in range(size*2):assert(game.submit(seat,{"seq":game.next_sequence(seat),"op":"ready"}).ok)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		game.advance_tick()
		if game.finished:break
	assert(game.finished and game.winner==0)
	return game
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var base:=SiegeRankedLadder.new("user://team-test-identities.json")
	var ids:Array=[]
	for i in range(8):ids.append(base.register("Team Player %d"%i).id)
	var identity_before:=base.players.duplicate(true)
	var team=TeamLadder.new(base,"user://team-test-rankings.json")
	assert(team.leaderboard(2).is_empty() and team.leaderboard(4).is_empty())
	assert(team.profile(2,ids[0]).rating==1000 and team.profile(4,ids[0]).rating==1000)
	var new_rank:Dictionary=team.personal_standing(2,ids[0])
	assert(new_rank.position==0 and new_rank.population==0 and new_rank.remaining==150 and new_rank.next_tier=="SILVER")
	assert(team.record_match("a".repeat(32),ids.slice(0,4),TeamMatch.new(data,2)).is_empty())
	var two=actual_match(2,data)
	var bad=ids.slice(0,4);bad[3]=bad[0]
	assert(team.record_match("a".repeat(32),bad,two).is_empty())
	var r:Dictionary=team.record_match("a".repeat(32),ids.slice(0,4),two)
	assert(r.deltas==[16,16,-16,-16] and team.record_match("a".repeat(32),ids.slice(0,4),two).is_empty())
	assert(team.profile(2,ids[0]).rating==1016 and team.profile(2,ids[2]).rating==984 and team.profile(4,ids[0]).rating==1000)
	var played_rank:Dictionary=team.personal_standing(2,ids[0])
	assert(played_rank.position==1 and played_rank.population==4 and played_rank.remaining==134 and team.personal_standing(4,ids[0]).position==0)
	assert(team.personal_standing(2,ids[2]).position==3 and team.personal_standing(2,ids[2]).remaining==166)
	var four=actual_match(4,data)
	r=team.record_match("b".repeat(32),ids,four)
	assert(r.deltas==[16,16,16,16,-16,-16,-16,-16])
	assert(team.leaderboard(2).size()==4 and team.leaderboard(4).size()==8 and team.profile(2,ids[0]).rating==1016 and team.profile(4,ids[0]).rating==1016)
	var reopened=TeamLadder.new(base,"user://team-test-rankings.json")
	assert(reopened.healthy and reopened.leaderboard(2)==team.leaderboard(2) and reopened.leaderboard(4)==team.leaderboard(4))
	assert(base.players==identity_before and base.matches.is_empty())
	var h2:Dictionary=reopened.personal_history(2,ids[0]);var h4:Dictionary=reopened.personal_history(4,ids[0])
	assert(h2.rows.size()==1 and h4.rows.size()==1 and h2.rows[0].rating_after==1016 and h4.rows[0].rating_after==1016)
	assert(h2.rows[0].own_score[0]==4 and h4.rows[0].own_score[0]==8 and h2.rows[0].arena=="Sakura Crossroads")
	assert(not h2.rows[0].has("accounts") and not h2.rows[0].has("ordinal") and reopened.personal_history(2,ids[7]).rows.is_empty())
	assert(reopened.personal_history(2,ids[2]).rows[0].outcome=="loss" and reopened.personal_history(2,ids[2]).rows[0].delta==-16)
	var older:Dictionary=reopened.matches.duplicate(true);older["a".repeat(32)].erase("ordinal")
	assert(reopened.persist(reopened.modes.duplicate(true),older))
	assert(reopened.personal_history(2,ids[0]).rows.is_empty() and reopened.personal_history(2,ids[0]).legacy_count==1 and reopened.profile(2,ids[0]).rating==1016)
	var legacy=TeamLadder.new(base,"user://team-test-rankings.json")
	assert(legacy.healthy and legacy.personal_history(2,ids[0]).legacy_count==1)
	# Corrupt independent fixture copies must fail closed without touching
	# the real paired identity or valid ranking store.
	var clean:Dictionary={"schema":1,"season":SiegeRankedDuel.SEASON,"modes":legacy.modes,"matches":legacy.matches}
	for i in range(6):
		var broken:Dictionary=clean.duplicate(true)
		var entry:Dictionary=broken.matches["b".repeat(32)]
		match i:
			0:entry.result.team_scores[0][2]={"invalid":true}
			1:entry.accounts[1]=entry.accounts[0]
			2:entry.result.winner=1
			3:entry.ratings_after[0]=-1
			4:entry.ordinal=90000
			5:entry.result.forfeited_seats=[0,0]
		var path:="user://team-invalid-%d.json"%i
		var file:=FileAccess.open(path,FileAccess.WRITE);file.store_string(JSON.stringify(broken));file.close()
		var before:=FileAccess.get_file_as_string(path)
		var invalid=TeamLadder.new(base,path)
		assert(not invalid.healthy and invalid.leaderboard(4).is_empty() and invalid.profile(4,ids[0]).is_empty())
		assert(FileAccess.get_file_as_string(path)==before and base.players==identity_before)
	assert(TeamLadder.new(base,"user://team-test-rankings.json").healthy)

	for row in reopened.leaderboard(4):assert(not row.has("token_hash") and not row.has("id"))
	print("NATIVE_TEAM_LADDER PASS actual 2v2 and 4v4 results, distinct zero-sum ranks, duplicate/inactive rejection, atomic reload, one-on-one unchanged")
	quit()
