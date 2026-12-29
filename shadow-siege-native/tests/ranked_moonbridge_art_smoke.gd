extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;scene.set_process(false)
	scene.show_ranked_lobby();await process_frame
	scene.ranked_lobby.moonbridge_practice_button.pressed.emit()
	await process_frame;await process_frame
	var field=scene.field
	var art:=load("res://assets/ranked-moonbridge-painted.webp") as Texture2D
	assert(art!=null and art.get_size()==Vector2(1402,1122))
	assert(field.moonbridge_arena and field.backdrop_path==field.MOONBRIDGE_ARENA_PATH and field.backdrop==art)
	var data:Dictionary=scene.catalog
	var duel:=SiegeRankedDuel.new(data,SiegeRankedDuel.MOONBRIDGE_RULESET)
	var arena:=SiegeRankedArena.new();arena.setup(data,duel.ruleset);root.add_child(arena);arena.size=Vector2(690,552)
	await process_frame;await process_frame
	var terrain:=arena.terrain
	assert(terrain.background==art and terrain.road_art.resource_path.ends_with("frost-road-stone-hd.webp"))
	assert(terrain.routes[0]==duel.boards[0].path and terrain.routes[1]==duel.boards[0].alternate_path and terrain.blocked==duel.boards[0].blocked_cells)
	var union:Dictionary={}
	for lane in range(terrain.routes.size()):
		for raw in terrain.routes[lane]:
			var cell:=Vector2i(raw)
			union[cell]=int(union.get(cell,0))|(1<<lane)
	assert(terrain.road_coverage==union and terrain.road_coverage.values().has(3))
	assert(terrain.road_coverage[Vector2i(9,0)]==2 and terrain.road_coverage[Vector2i(0,1)]==1)
	var before:=terrain.draw_count
	for i in range(6):
		duel.advance_tick();arena.apply_snapshot(duel.state_for(0));await process_frame
	assert(terrain.draw_count==before)
	arena.queue_free()
	scene.start(0);await process_frame
	assert(not scene.field.moonbridge_arena and scene.field.backdrop_path==scene.field.PAINTED_REALMS[0])
	scene.queue_free();await process_frame
	print("NATIVE_MOONBRIDGE_ART PASS original native-resolution courtyard shared by actual offline practice and network-ready renderer, exact road union, static cache, campaign art unchanged")
	quit()
