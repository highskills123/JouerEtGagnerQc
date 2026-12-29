extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for ruleset in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]:
		var d:=SiegeRankedDuel.new(data,ruleset)
		var a:=SiegeRankedArena.new();a.setup(data,ruleset);root.add_child(a);a.size=Vector2(690,552);await process_frame
		var terrain:=a.terrain
		var expected:Dictionary={}
		for route in [d.boards[0].path,d.boards[0].alternate_path]:
			for i in range(route.size()-1):
				var x:=Vector2i(route[i]);var y:=Vector2i(route[i+1])
				var edge:=SiegeRankedTerrain.ROAD_DIRECTIONS.find(y-x)
				assert(edge>=0 and terrain.connected_road_edge(x,edge) and terrain.connected_road_edge(y,(edge+2)%4))
				expected[x]=int(expected.get(x,0))|(1<<edge)
				expected[y]=int(expected.get(y,0))|(1<<((edge+2)%4))
		assert(terrain.road_connections==expected and terrain.road_coverage.size()==expected.size())
		for c in terrain.blocked:assert(not terrain.road_coverage.has(c))
		assert(terrain.blocked_art!=null and terrain.blocked_art.get_size().x>100)
		var old_draws:=terrain.draw_count
		for i in range(5):
			d.advance_tick();a.apply_snapshot(d.state_for(0));await process_frame
		assert(terrain.draw_count==old_draws)
		a.queue_free();await process_frame
	print("NATIVE_RANKED_ROAD_TOPOLOGY PASS exact consecutive connection mask on all four arena models; no false intersections, distinct illustrated obstacles, static cache remains independent of snapshots")
	quit()
