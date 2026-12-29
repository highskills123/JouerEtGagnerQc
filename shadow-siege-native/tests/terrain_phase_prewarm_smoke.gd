extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);scene.field.set_process(false);await process_frame
	var f=scene.field;var b=scene.battle
	var build_key:String=f.static_cache_signature()
	var wave_key:String=f.static_cache_signature(0)
	assert(build_key==f.static_cache_signature(1) and wave_key!=build_key)
	var builds:int=f.signature_builds
	for i in range(1000):
		assert(f.static_cache_signature(0)==wave_key and f.static_cache_signature(1)==build_key)
	assert(f.signature_builds==builds)
	b.gold+=10;assert(f.static_cache_signature(0)==wave_key)
	# Test the two-surface exchange using disposable structural surfaces.
	# The real graphical cache and pixel layering are Android checks.
	var a:Array=f.make_terrain_surface();var c:Array=f.make_terrain_surface()
	f.static_view=a[0];f.static_canvas=a[1];f.static_signature=build_key;f.static_ready=true
	f.reserve_view=c[0];f.reserve_canvas=c[1];f.reserve_signature=wave_key;f.reserve_ready=false
	assert(not f.can_swap_static_cache(wave_key))
	f.reserve_ready=true;assert(f.can_swap_static_cache(wave_key))
	assert(b.begin_wave() and f.static_cache_signature()==wave_key)
	assert(f.swap_static_cache(wave_key))
	assert(f.static_view==c[0] and f.reserve_view==a[0] and f.static_ready and f.reserve_ready)
	b.phase="build";assert(f.can_swap_static_cache(f.static_cache_signature()))
	assert(f.swap_static_cache(build_key) and f.static_view==a[0] and f.reserve_view==c[0])
	f.size+=Vector2(40,40);assert(not f.can_swap_static_cache(f.static_cache_signature(0)))
	assert(f.signature_builds==builds+1)
	print("NATIVE_TERRAIN_PHASE_PREWARM PASS exact keys, two ready surface exchanges, pending/resize rejection")
	quit()
