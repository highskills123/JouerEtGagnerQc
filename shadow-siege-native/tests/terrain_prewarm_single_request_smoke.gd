extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field;var b=scene.battle
	var key:String=f.static_cache_signature(0)
	var surface:Array=f.make_terrain_surface()
	f.reserve_view=surface[0];f.reserve_canvas=surface[1]
	f.reserve_signature=key;f.reserve_ready=false;f.reserve_requested_at=1000;f.reserve_generation=1
	assert(f.reserve_waiting_for_key(key,1100))
	assert(not f.reserve_waiting_for_key(f.static_cache_signature(1),1100))
	assert(not f.cancel_expired_reserve(key,1499))
	assert(not f.reserve_waiting_for_key(key,1500))
	assert(f.cancel_expired_reserve(key,1500) and f.reserve_generation==2 and f.reserve_signature.is_empty())
	# A valid completed reserve still swaps normally, without cancellation.
	f.reserve_signature=key;f.reserve_ready=true;f.reserve_requested_at=0
	assert(not f.reserve_waiting_for_key(key,1600))
	assert(not f.cancel_expired_reserve(key,1600) and f.can_swap_static_cache(key))
	assert(b.begin_wave() and f.swap_static_cache(key))
	print("NATIVE_TERRAIN_SINGLE_REQUEST PASS one pending exact wave prewarm, bounded recovery and ready swap")
	quit()
