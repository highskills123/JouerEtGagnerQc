extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=SiegeRankedDuel.new(catalog)
	var before:=duel.state_for(0)
	var other:=duel.state_for(1)
	assert(before.gold==other.gold and before.lives==other.lives and duel.boards[0].map==duel.boards[1].map)
	assert(duel.boards[0].hero_id==duel.boards[1].hero_id and duel.boards[0].guardian_access==duel.boards[1].guardian_access)
	assert(not duel.submit(0,{"seq":0,"op":"score","score":999}).ok)
	assert(not duel.submit(0,{"seq":0,"op":"place","kind":"spirit","x":1,"y":3,"gold":99999}).ok)
	assert(not duel.submit(-1,{"seq":0,"op":"ready"}).ok)
	assert(not duel.submit(0,{"seq":1,"op":"ready"}).ok)
	assert(not duel.submit(0,{"seq":0,"op":"place","kind":"oath","x":1,"y":3}).ok)
	assert(duel.state_for(0).gold==before.gold and duel.state_for(0).next_seq==1)
	assert(not duel.submit(0,{"seq":1,"op":"place","kind":"spirit","x":1.5,"y":3}).ok)
	assert(not duel.submit(0,{"seq":2,"op":"place","kind":"spirit","x":999,"y":3}).ok)
	var b:=duel.boards[0]
	# Legal placements selected from the actual Crossroads route.
	var placed:=0
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4),Vector2i(7,3),Vector2i(7,2)]:
		duel.advance_tick()
		var seq:=duel.next_seq[0]
		var cmd:={"seq":seq,"op":"place","kind":"spirit","x":cell.x,"y":cell.y}
		if duel.submit(0,cmd).ok:
			placed+=1
			assert(not duel.submit(0,cmd).ok) # replay consumes no gold
	assert(placed>=4 and b.gold<before.gold and duel.boards[1].gold==other.gold)
	assert(duel.submit(0,{"seq":duel.next_seq[0],"op":"ready"}).ok)
	assert(duel.submit(1,{"seq":0,"op":"ready"}).ok)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		duel.advance_tick()
		if duel.finished:break
	assert(duel.finished and duel.winner==0 and duel.score_for(0)[0]>=duel.score_for(1)[0])
	assert(duel.result.score_a==duel.score_for(0) and duel.result.score_b==duel.score_for(1))
	assert(not duel.submit(0,{"seq":duel.next_seq[0],"op":"ready"}).ok)
	assert(duel.compare_scores([3,10,30],[3,10,30])==-1)
	var tied:=SiegeRankedDuel.new(catalog)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		tied.advance_tick()
		if tied.finished:break
	assert(tied.finished and tied.winner==-1 and tied.result.score_a==tied.result.score_b)
	print("NATIVE_RANKED_DUEL PASS identical actual boards, legal opponent actions, injection/replay rejection, automatic countdown, genuine winner and genuine draw")
	quit()
