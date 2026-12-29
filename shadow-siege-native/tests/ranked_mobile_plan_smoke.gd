extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=SiegeRankedDuel.new(data)
	assert(duel.submit(0,{"seq":0,"op":"move","x":4,"y":0}).ok)
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		duel.advance_tick()
		assert(duel.submit(0,{"seq":duel.next_seq[0],"op":"place","kind":"spirit","x":cell.x,"y":cell.y}).ok)
	assert(duel.submit(0,{"seq":duel.next_seq[0],"op":"ready"}).ok)
	assert(duel.submit(1,{"seq":0,"op":"ready"}).ok)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		duel.advance_tick()
		if duel.finished:break
	assert(duel.finished and duel.winner==0)
	print("NATIVE_RANKED_MOBILE_PLAN PASS actual relocated hero strategy wins versus independent idle practice opponent: ",duel.result.score_a," vs ",duel.result.score_b)
	quit()
