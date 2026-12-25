extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field
	# V840's measured regression motivated reverting the additional
	# retained display child, not deleting the proven one-shot cache.
	assert(not f.has_node("CachedTerrainDisplay"))
	var prep:String=f.static_cache_signature()
	assert(not prep.is_empty())
	var b=scene.battle
	b.gold+=10;assert(f.static_cache_signature()==prep)
	assert(b.begin_wave())
	var active:String=f.static_cache_signature()
	assert(active!=prep)
	b.spawn("scout");assert(f.static_cache_signature()==active)
	f.size+=Vector2(40,40);assert(f.static_cache_signature()!=active)
	print("NATIVE_STATIC_LAYER_ROLLBACK PASS direct cached quad path, existing phase/size invalidation and no extra display node")
	quit()
