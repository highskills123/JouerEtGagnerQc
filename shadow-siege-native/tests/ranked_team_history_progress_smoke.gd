extends SceneTree
const TEAM=preload("res://pvp/ranked_team_match.gd")
const LADDER=preload("res://pvp/ranked_team_ladder.gd")
func _initialize()->void:call_deferred("run")
func win(data:Dictionary)->RefCounted:
	var game=TEAM.new(data,2)
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		for seat in range(2):game.submit(seat,{"seq":game.next_sequence(seat),"op":"place","kind":"spirit","x":cell.x,"y":cell.y})
		game.advance_tick()
	for seat in range(2):assert(game.board_for(seat).towers.size()>=4 and game.board_for(seat).gold>=0)
	for seat in range(4):assert(game.submit(seat,{"seq":game.next_sequence(seat),"op":"ready"}).ok)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		game.advance_tick()
		if game.finished:break
	assert(game.finished and game.winner==0)
	return game
func draw(data:Dictionary,size:int,arena:String)->RefCounted:
	var game=TEAM.new(data,size,arena)
	for seat in range(size*2):game.forfeit_seat(seat)
	game.advance_tick()
	assert(game.finished and game.winner==-1)
	return game
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var accounts:=SiegeRankedLadder.new("user://team-records-identity.json")
	var ids:Array=[]
	for i in range(8):ids.append(accounts.register("Record Player %d"%i).id)
	var path:="user://team-records.json"
	var ladder=LADDER.new(accounts,path)
	var a:String=ids[0]
	assert(not ladder.personal_history(2,a).has("win_streak") and not ladder.personal_history(4,a).has("arena_records"))
	var one:="a".repeat(32);var two:="b".repeat(32);var four:="c".repeat(32)
	var real_win:Dictionary=ladder.record_match(one,ids.slice(0,4),win(data))
	var real_draw:Dictionary=ladder.record_match(two,ids.slice(0,4),draw(data,2,SiegeRankedDuel.MOONBRIDGE_RULESET))
	var real_four:Dictionary=ladder.record_match(four,ids,draw(data,4,SiegeRankedDuel.CLOCKWORK_RULESET))
	assert(not real_win.is_empty() and not real_draw.is_empty() and not real_four.is_empty())
	var h2:Dictionary=ladder.personal_history(2,a);var h4:Dictionary=ladder.personal_history(4,a)
	assert(h2.win_streak=={"current":0,"best":1,"dated_matches":2,"legacy_count":0})
	assert(h4.win_streak=={"current":0,"best":0,"dated_matches":1,"legacy_count":0})
	assert(h2.arena_records.rows==[{"arena":"Sakura Crossroads","wins":1,"losses":0,"draws":0,"rp":real_win.deltas[0]},{"arena":"Moonbridge","wins":0,"losses":0,"draws":1,"rp":real_draw.deltas[0]}])
	assert(h4.arena_records.rows==[{"arena":"Clockwork Gauntlet","wins":0,"losses":0,"draws":1,"rp":real_four.deltas[0]}])
	# A temporary synthetic chronology fixture checks a streak beyond the 12-row
	# display limit. The original real match remains an unordered legacy result.
	var fixture:Dictionary=ladder.matches.duplicate(true)
	fixture[one].erase("ordinal")
	for i in range(14):
		var row:Dictionary=fixture[one].duplicate(true)
		row.ordinal=fixture.size()+1;fixture["%032x"%(100+i)]=row
	assert(ladder.persist(ladder.modes.duplicate(true),fixture))
	var result:Dictionary=ladder.personal_history(2,a)
	assert(result.rows.size()==12 and result.win_streak=={"current":14,"best":14,"dated_matches":15,"legacy_count":1})
	assert(result.arena_records.rows[0]=={"arena":"Sakura Crossroads","wins":15,"losses":0,"draws":0,"rp":15*real_win.deltas[0]})
	assert(ladder.personal_history(4,a)==h4 and accounts.matches.is_empty())
	var other:Dictionary=ladder.personal_history(2,ids[2])
	assert(other.win_streak.current==0 and other.arena_records.rows[0].losses==15 and other.arena_records.rows[0].rp==-15*real_win.deltas[0])
	var reopen=LADDER.new(accounts,path)
	assert(reopen.healthy and reopen.personal_history(2,a)==result and reopen.personal_history(4,a)==h4)
	var payload:=JSON.stringify(result)
	for id in ids:assert(str(id) not in payload)
	assert("ordinal" not in payload and "token_hash" not in payload and "accounts" not in payload)
	print("NATIVE_TEAM_HISTORY_PROGRESS PASS genuine independent 2v2/4v4 arena results and synthetic bounded-display streak, legacy and privacy")
	quit()
