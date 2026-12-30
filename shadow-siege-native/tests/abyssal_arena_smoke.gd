extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeAbyssalBattle.new(data,"yuki")
	var a:=SiegeAbyssalArena.new();root.add_child(a);a.size=Vector2(680,650);await process_frame;a.setup_battle(b);await process_frame
	assert(a.terrain.art.resource_path==SiegeAbyssalTerrain.ABYSSAL_ART and a.terrain.art.get_width()==1536)
	assert(a.terrain.routes.size()==2 and a.actors.routes.size()==2)
	for lane in range(2):
		var route:=b.path if lane==0 else b.alternate_path
		assert(a.terrain.routes[lane]==PackedVector2Array(route) and a.terrain.map_route(lane).size()==route.size())
	assert((a.terrain as SiegeAbyssalTerrain).pillars.size()==4 and not a.build_hint(Vector2i(3,1)) and not a.build_hint(Vector2i(b.path[0])))
	var picked:Array[Vector2i]=[];a.cell_pressed.connect(func(p):picked.append(p))
	var pad:=Vector2i(7,5);assert(a.build_hint(pad))
	var input:=InputEventScreenTouch.new();input.index=0;input.position=a.point(Vector2(pad));input.pressed=true;a._gui_input(input);input.pressed=false;a._gui_input(input)
	assert(picked==[pad]);assert(b.place(pad,"spirit"));a.refresh_battle()
	assert(a.state.towers.size()==1 and a.actors.guardian_texture(a.state.towers[0])!=null)
	assert(a.focus_gate(0) and a.visible_cell(Vector2i(b.path[0])) and a.focus_gate(1) and a.visible_cell(Vector2i(b.alternate_path[0])))
	a.set_zoom(0)
	assert(b.begin_wave())
	var seen:Dictionary={};var real_arrow:=false
	for i in range(1000):
		b.step(1.0/30.0);a.refresh_battle()
		for row in a.state.enemies:
			for e in b.enemies:
				if e.id!=row.id:continue
				assert(row.lane==e.lane and Vector2(row.at[0],row.at[1]).distance_to(b.point(e))<.001)
				seen[e.lane]=true
		if not a.state.projectiles.is_empty():real_arrow=true
		if seen.size()==2 and real_arrow:break
	assert(seen.size()==2 and real_arrow)
	var screenshot_ready:bool=a.terrain.art.get_height()>900 and a.terrain.art.get_height()<1100
	assert(screenshot_ready)
	a.queue_free();await process_frame
	print("NATIVE_ABYSSAL_ARENA PASS real original terrain, two exact routes, real paid touch, legal blocks, gate zoom, true dual-lane movement and actual archer arrow")
	quit()
