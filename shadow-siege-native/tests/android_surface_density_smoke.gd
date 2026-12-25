extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);scene.set_process(false);scene.field.set_process(false);await process_frame
	var f=scene.field;var logical:=Vector2(720,1280)
	assert(is_equal_approx(f.physical_viewport_density(logical,Vector2(720,1280),Vector2(1080,1920),1.0),1.5))
	assert(is_equal_approx(f.physical_viewport_density(logical,Vector2(1080,1920),Vector2(1080,1920),1.0),1.5))
	assert(is_equal_approx(f.physical_viewport_density(logical,Vector2(720,1280),Vector2(720,1280),1.0),1.0))
	assert(is_equal_approx(f.physical_viewport_density(logical,Vector2.ZERO,Vector2.ZERO,1.25),1.25))
	assert(is_equal_approx(f.physical_viewport_density(logical,Vector2(1080,1800),Vector2.ZERO,1.0),1800.0/1280.0))
	assert(f.terrain_cache_pixels_for(Vector2(692,599),1.5,"cinematic")==Vector2i(1038,899))
	assert(f.terrain_cache_pixels_for(Vector2(692,599),1.5,"balanced")==Vector2i(692,599))
	var before:PackedVector2Array=f.route_geometry();var cell:Vector2i=f.local_cell(f.center(Vector2i(1,1)))
	assert(f.route_geometry()==before and f.local_cell(f.center(Vector2i(1,1)))==cell)
	print("NATIVE_ANDROID_SURFACE_DENSITY PASS physical 1080 vs logical 720, bounded cache, Balanced 1x and unchanged route/touch geometry")
	quit()
