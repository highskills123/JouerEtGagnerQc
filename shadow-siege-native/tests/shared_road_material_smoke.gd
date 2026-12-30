extends SceneTree
func _initialize()->void:call_deferred("run")
func verify_mesh(t:SiegeSharedTerrain)->void:
	t.ensure_road_surface()
	var expected_edges:Dictionary={};var expected_points:Dictionary={}
	for route in t.routes:
		for p in route:expected_points[p]=true
		for i in range(route.size()-1):
			if route[i]!=route[i+1]:expected_edges[SiegeSharedRoadSurface.edge_key(route[i],route[i+1])]=true
	assert(t.road_mesh.segments.size()==expected_edges.size() and t.road_mesh.joints.size()==expected_points.size())
	for e in t.road_mesh.segments:assert(expected_edges.has(e))
	for p in t.road_mesh.joints:assert(expected_points.has(p))
	assert(t.road_material!=null and t.road_material.get_size()==Vector2(1024,1024))
	var expected_guides:int=0
	for lane in range(t.routes.size()):
		var route:=t.routes[lane]
		for i in range(2,route.size()-2,3):
			if route[i]!=route[i+1]:expected_guides+=1
	assert(t.road_mesh.guides.size()==expected_guides)
	for g in t.road_mesh.guides:
		var route:=t.routes[int(g.lane)]
		var found:=false
		for i in range(2,route.size()-2,3):
			if route[i]==g.cell and (route[i+1]-route[i]).normalized().is_equal_approx(g.direction):found=true;break
		assert(found)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var grand:=SiegeGrandEconomyBoard.new(data)
	var t:=SiegeSharedTerrain.new();root.add_child(t);t.setup(SiegeSharedProjection.geometry(grand))
	t.set_view(Rect2(15,20,675,675),25)
	verify_mesh(t)
	assert(t.road_material_path==SiegeSharedTerrain.ROAD_EMBER and t.road_mesh.segments.size()==92 and t.road_mesh.joints.size()==93 and t.road_mesh.guides.size()==28)
	var p:=Vector2(13,13)
	var first:=t.road_material_uv(PackedVector2Array([t.point(p)]))[0]
	assert(first.is_equal_approx(Vector2(2.7,2.7)))
	var count:=t.road_mesh_builds
	t.set_view(Rect2(-220,-100,1350,1350),50);verify_mesh(t)
	assert(t.road_mesh_builds==count and t.road_material_uv(PackedVector2Array([t.point(p)]))[0].is_equal_approx(first))
	assert(t.texture_repeat==CanvasItem.TEXTURE_REPEAT_ENABLED)
	var style_paths:Dictionary={
		"convergence-citadel-painted.webp":SiegeSharedTerrain.ROAD_FROST,
		"grand-convergence-painted.webp":SiegeSharedTerrain.ROAD_FROST,
		"grand-ember-exchange-painted.webp":SiegeSharedTerrain.ROAD_EMBER,
		"runeforge-draft-painted.webp":SiegeSharedTerrain.ROAD_FROST,
		"runeforge-fusion-painted.webp":SiegeSharedTerrain.ROAD_EMBER,
		"astral-spire-painted.webp":SiegeSharedTerrain.ROAD_FROST,
		"labyrinth-bastion-painted.webp":SiegeSharedTerrain.ROAD_DEFAULT,
		"heroic-labyrinth-painted.webp":SiegeSharedTerrain.ROAD_EMBER,
		"echo-gate-painted.webp":SiegeSharedTerrain.ROAD_TIDE,
		"abyssal-convergence-painted.webp":SiegeSharedTerrain.ROAD_TIDE,
		"crownbreaker-sanctum-painted.webp":SiegeSharedTerrain.ROAD_DEFAULT,
		"elemental-covenant-painted.webp":SiegeSharedTerrain.ROAD_JADE}
	for name in style_paths:
		t.art=load("res://assets/"+name);verify_mesh(t)
		assert(t.road_material_path==style_paths[name] and t.road_style_key==t.art.resource_path and t.road_mesh_builds==count)
		assert(t.road_rim==t.road_style_for(t.art.resource_path).rim and t.road_material_tint==t.road_style_for(t.art.resource_path).tint)
	t.queue_free()
	var maze:=SiegeMazeBattle.new(data)
	var m:=SiegeMazeTerrain.new();root.add_child(m);m.setup_maze(maze);m.set_view(Rect2(0,0,640,440),40);verify_mesh(m)
	var old_mesh:=m.road_mesh_builds;var old_count:int=m.road_mesh.joints.size()
	assert(m.road_material_path==SiegeSharedTerrain.ROAD_DEFAULT and old_count==maze.path.size())
	assert(maze.place(Vector2i(1,5),"blade"))
	m.setup_maze(maze);verify_mesh(m)
	assert(m.road_mesh_builds==old_mesh+1 and m.road_mesh.joints.size()==maze.path.size() and m.road_mesh.joints.size()>old_count)
	assert(not m.road_mesh.joints.has(Vector2(1,5)))
	m.queue_free();await process_frame
	print("NATIVE_SHARED_ROAD_MATERIAL PASS actual 92/93 Grand edges/joints, original 1024px stone, world-stable repeated UV, 12 arena-specific material styles, 28 real colored direction guides and paid Maze reroute")
	quit()
