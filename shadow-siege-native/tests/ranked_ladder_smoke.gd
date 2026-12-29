extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var path:="user://isolated-ladder-smoke.json"
	var ladder:=SiegeRankedLadder.new(path)
	assert(ladder.healthy)
	var a:=ladder.register("Aki Alpha")
	var b:=ladder.register("Yuki Beta")
	assert(not a.is_empty() and not b.is_empty())
	assert(ladder.register("aki alpha").is_empty() and ladder.register("<script>").is_empty())
	assert(ladder.authenticate(a.id,a.token) and not ladder.authenticate(a.id,b.token))
	assert(not ladder.public_profile(a.id).has("token_hash"))
	var duel:=SiegeRankedDuel.new(catalog)
	assert(ladder.record_match("0123456789abcdef0123456789abcdef",a.id,b.id,duel).is_empty())
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4),Vector2i(7,3)]:
		duel.advance_tick();duel.submit(0,{"seq":duel.next_seq[0],"op":"place","kind":"spirit","x":cell.x,"y":cell.y})
	for i in range(SiegeRankedDuel.MAX_TICKS):
		duel.advance_tick()
		if duel.finished:break
	assert(duel.winner==0)
	var result:=ladder.record_match("0123456789abcdef0123456789abcdef",a.id,b.id,duel)
	assert(result.delta_a==16 and result.delta_b==-16 and result.a.wins==1 and result.b.losses==1)
	assert(result.a.rating+result.b.rating==2000)
	assert(ladder.record_match("0123456789abcdef0123456789abcdef",a.id,b.id,duel).is_empty())
	assert(ladder.record_match("1123456789abcdef0123456789abcdef",a.id,a.id,duel).is_empty())
	var reopened:=SiegeRankedLadder.new(path)
	assert(reopened.healthy and reopened.authenticate(a.id,a.token) and reopened.authenticate(b.id,b.token))
	assert(reopened.public_profile(a.id).rating==1016 and reopened.leaderboard()[0].name=="Aki Alpha")
	assert(reopened.record_match("0123456789abcdef0123456789abcdef",a.id,b.id,duel).is_empty())
	print("NATIVE_RANKED_LADDER PASS persistent private identities, authenticated tokens, exact genuine duel Elo, public projection, no self-match or duplicate rating")
	quit()
