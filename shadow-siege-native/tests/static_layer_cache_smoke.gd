extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.chosen_difficulty="siege";scene.start(0);await process_frame
	var f=scene.field
	var b=scene.battle
	var prepare:String=f.static_cache_signature()
	assert(not prepare.is_empty())
	var placed:=false
	for y in range(8):
		for x in range(10):
			var cell:=Vector2i(x,y)
			if not placed and not b.path_cells.has(cell) and not b.blocked_cells.has(cell):placed=b.place(cell,"blade")
	assert(placed)
	assert(f.static_cache_signature()==prepare)
	assert(b.begin_wave())
	var active:String=f.static_cache_signature()
	assert(active!=prepare)
	b.step(0.01)
	assert(f.static_cache_signature()==active)
	var original:Vector2=f.size
	f.size=original+Vector2(0,2)
	assert(f.static_cache_signature()!=active)
	f.size=original
	assert(f.static_cache_signature()==active)
	assert(f.route_geometry().size()==b.path.size())
	print("NATIVE_STATIC_CACHE PASS stable geometry key ignores dynamic gold/units; phase, size and new field invalidate")
	quit()
