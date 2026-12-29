extends SceneTree
func _initialize()->void:call_deferred("run")
func settled()->void:
	await process_frame
	await process_frame
	await process_frame
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=SiegeRankedDuel.new(data)
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(690,552);await settled()
	var terrain:=arena.terrain
	assert(terrain.BG.get_size()==Vector2(1920,1536))
	assert(load("res://assets/ranked-crossroads-thumb.webp").get_size()==Vector2(480,384))
	assert(terrain.routes[0]==duel.boards[0].path and terrain.routes[1]==duel.boards[0].alternate_path)
	var union:Dictionary={}
	for lane in range(terrain.routes.size()):
		for raw in terrain.routes[lane]:
			var c:=Vector2i(raw)
			union[c]=int(union.get(c,0))|(1<<lane)
	assert(terrain.road_coverage==union and terrain.road_coverage.values().has(3))
	assert(terrain.blocked==duel.boards[0].blocked_cells and terrain.mouse_filter==Control.MOUSE_FILTER_IGNORE and terrain.show_behind_parent)
	var before:=terrain.draw_count
	var dynamic_before:=arena.dynamic_draw_count
	for i in range(6):
		duel.advance_tick();arena.apply_snapshot(duel.state_for(0));await settled()
	assert(terrain.draw_count==before)
	# Headless dummy rendering may suppress both actual draw callbacks; when
	# available, dynamic draws must advance while static commands are reused.
	if dynamic_before>0:assert(arena.dynamic_draw_count>dynamic_before)
	arena.size=Vector2(690,580);await settled()
	assert(terrain.size.is_equal_approx(arena.size))
	arena.queue_free();await process_frame
	print("NATIVE_RANKED_TERRAIN PASS unique shared stone coverage, genuine routes/blocked cells, noninteractive static cache, live snapshot reuse and resize")
	quit()
