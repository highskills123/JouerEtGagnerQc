extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.CLOCKWORK_RULESET)
	var a:=SiegeRankedArena.new();a.setup(data,SiegeRankedDuel.CLOCKWORK_RULESET);root.add_child(a);a.size=Vector2(690,552);await process_frame
	var terrain:=a.terrain
	assert(terrain.background.resource_path.ends_with("ranked-clockwork-painted.webp") and terrain.background.get_size()==Vector2(1402,1122))
	assert(terrain.routes[0]==d.boards[0].path and terrain.routes[1]==d.boards[0].alternate_path and terrain.blocked==d.boards[0].blocked_cells)
	assert(terrain.road_connections.size()==terrain.road_coverage.size() and terrain.road_connections.size()==44)
	assert(terrain.blocked.size()==5 and terrain.blocked_art.resource_path.ends_with("obstacle-clockwork.webp"))
	assert(terrain.blocked_art.get_size()==Vector2(512,512) and terrain.blocked_art.get_image().get_pixel(0,0).a==0.0)
	var f=load("res://scripts/field.gd").new()
	assert(f.clockwork_obstacle_art==null)
	f.realm_index=13;assert(f.blocked_texture()==terrain.blocked_art)
	f.realm_index=10;assert(f.blocked_texture().resource_path.ends_with("obstacle-cargo.webp"))
	f.free()
	for cell in terrain.blocked:assert(not d.boards[0].place(cell,"blade"))
	assert(SiegeRankedDuel.CLOCKWORK_RULESET in SiegeRankedServer.AVAILABLE_ARENAS)
	var draws:=terrain.draw_count
	for i in range(5):d.advance_tick();a.apply_snapshot(d.state_for(0));await process_frame
	assert(terrain.draw_count==draws)
	a.queue_free();await process_frame
	print("NATIVE_CLOCKWORK_ART PASS original native-resolution painted backdrop, exact two-route union and block layout, unchanged static terrain cache, fourth arena negotiated by capability")
	quit()
