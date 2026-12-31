extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var a:=SiegeMazeArena.new();root.add_child(a);a.size=Vector2(690,820);await process_frame
	for heroic in [false,true]:
		var b:=SiegeMazeBattle.new(data,heroic,true)
		a.setup_battle(b);await process_frame
		var terrain:=a.terrain as SiegeMazeTerrain
		assert(terrain.catacombs and terrain.art.resource_path==SiegeMazeTerrain.CATACOMBS_ART and terrain.art.get_size()==Vector2(855,1536))
		assert(terrain.pillar_art.resource_path==SiegeMazeTerrain.CATACOMBS_PILLAR_ART and terrain.pillar_art.get_size()==Vector2(512,512))
		var icon:=terrain.pillar_art.get_image();assert(icon.get_pixel(0,0).a<.02 and icon.get_pixel(256,256).a>.9)
		assert(terrain.pillars.size()==b.maze_blocks.size() and terrain.pillars.all(func(cell):return b.maze_blocks.has(cell)))
		assert(a.board_rect.size.y/a.size.y>=.98 and a.visible_cell(b.maze_gate) and a.visible_cell(b.maze_shrine))
		assert(a.shrine==b.maze_shrine and terrain.shrine==Vector2(b.maze_shrine) and terrain.routes[0]==PackedVector2Array(b.path))
		terrain.ensure_road_surface();terrain.ensure_landmarks()
		assert(terrain.road_material_path==SiegeSharedTerrain.ROAD_JADE and terrain.shrine_theme=="jade")
		assert(terrain.road_mesh.segments.size()==b.path.size()-1 and terrain.road_mesh.joints.size()==b.path.size())
		var candidate:=Vector2i(-1,-1)
		for cell in b.path:
			if b.candidate_route(Vector2i(cell)).size()>b.path.size():candidate=Vector2i(cell);break
		assert(candidate.x>=0)
		var old:=b.path.size();var gold:=b.gold
		a.preview(candidate);assert(a.apply_purchase("blade"))
		terrain.ensure_road_surface()
		assert(b.path.size()>old and b.gold==gold-int(data.towers.blade.cost) and terrain.routes[0]==PackedVector2Array(b.path))
		assert(terrain.road_mesh.segments.size()==b.path.size()-1 and terrain.road_mesh.joints.size()==b.path.size())
		print("CATACOMBS_ART_REAL ",heroic," height ",a.board_rect.size.y," path ",old," -> ",b.path.size()," blockers ",terrain.pillars.size())
	var old:=SiegeMazeBattle.new(data);a.setup_battle(old);await process_frame
	assert(a.terrain.art.resource_path==SiegeMazeTerrain.MAZE_ART and (a.terrain as SiegeMazeTerrain).pillar_art.resource_path==SiegeMazeTerrain.PILLAR)
	a.queue_free();await process_frame
	print("NATIVE_MAZE_CATACOMBS_ART PASS original portrait art/alpha barricades, actual 10x18 near-full-height route, paid detour updates, old map restored")
	quit()
