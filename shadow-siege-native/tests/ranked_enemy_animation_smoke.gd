extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=SiegeRankedDuel.new(data)
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(690,552)
	var board:=duel.boards[0]
	var types:=["scout","swift","armor","shield","healer","scarab"]
	for kind in types:
		board.spawn(kind,1)
		var e:Dictionary=board.enemies[-1]
		var frames:Dictionary={}
		for i in range(4):
			e.progress=float(i)*.125
			var state:=duel.state_for(0)
			var live:Dictionary=state.enemies[-1]
			assert(live.lane==1 and live.kind==kind and live.progress==e.progress and live.shield==e.shield)
			var art:=arena.enemy_art(live.kind,live.progress,live.shield)
			assert(art!=null and art.get_width()>=256)
			frames[art.resource_path]=true
		assert(frames.size()==4)
		if kind=="shield":
			var warded:=arena.enemy_art(kind,e.progress,e.shield)
			e.shield=0.0
			var live:Dictionary=duel.state_for(0).enemies[-1]
			var broken:=arena.enemy_art(kind,live.progress,live.shield)
			assert(warded.resource_path.contains("sentinel-walk") and broken.resource_path.contains("sentinel-unwarded") and broken!=warded)
	assert(arena.enemy_facing({"lane":1,"progress":1.2})==1.0)
	arena.queue_free();await process_frame
	print("NATIVE_RANKED_ENEMY_ANIMATION PASS actual server lane, six original four-pose monster families and shield break")
	quit()
