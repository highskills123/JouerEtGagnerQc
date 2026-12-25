extends SceneTree
func _initialize()->void:call_deferred("run")
func lane_edges(b)->Dictionary:
	var edges:Dictionary={}
	for lane in [b.path,b.alternate_path]:
		for i in range(1,lane.size()):
			var a:=Vector2i(lane[i-1]);var c:=Vector2i(lane[i])
			edges[[a,c]]=true;edges[[c,a]]=true
	return edges
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	for realm in range(scene.catalog.maps.size()):assert(scene.campaign.record_win(realm,15,15))
	for realm in range(scene.catalog.maps.size()):
		scene.start(realm);await process_frame;scene.field.set_process(false)
		var b=scene.battle
		var origin:=Vector2i(b.hero_cell)
		var end:=Vector2i(b.path[-1])
		if origin==end:end=Vector2i(b.path[0])
		var edge:Dictionary=lane_edges(b)
		assert(b.move_hero(end))
		var route:Array=b.hero_relocation_fx.route
		assert(route.size()>=2 and route[0]==origin and route[-1]==end)
		for i in range(1,route.size()):assert(edge.has([route[i-1],route[i]]))
		assert(b.hero_cell==Vector2(end) and b.attack_fx.is_empty())
		assert(b.hero_relocation_route(end,Vector2i(-1,-1)).is_empty())
	# Genuine dual lane setup: the actual lane junction is shared.
	scene.chosen_difficulty="siege";scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;assert(not b.alternate_path.is_empty())
	var origin:=Vector2i(b.hero_cell);var end:=Vector2i(b.alternate_path[0]);var edge:=lane_edges(b)
	assert(b.move_hero(end));var route:Array=b.hero_relocation_fx.route
	assert(route.size()>=2 and route[0]==origin and route[-1]==end)
	for i in range(1,route.size()):assert(edge.has([route[i-1],route[i]]))
	assert(b.hero_cell==Vector2(end) and b.attack_fx.is_empty())
	b.tick_fx(.5);assert(b.hero_relocation_fx.is_empty())
	print("NATIVE_HERO_ROUTE_ECHO PASS actual road adjacency on all 25 maps and dual-lane Sakura, exact immediate position, no extra damage")
	quit()
