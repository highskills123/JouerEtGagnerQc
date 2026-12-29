extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);scene.set_process(false);scene.field.set_process(false);await process_frame
	var f=scene.field;var b=scene.battle
	var logical:=Vector2(720,600)
	assert(f.terrain_cache_pixels_for(logical,1.0,"cinematic")==Vector2i(720,600))
	assert(f.terrain_cache_pixels_for(logical,1.5,"cinematic")==Vector2i(1080,900))
	assert(f.terrain_cache_pixels_for(logical,3.0,"cinematic")==Vector2i(1080,900))
	assert(f.terrain_cache_pixels_for(logical,3.0,"balanced")==Vector2i(720,600))
	var cap:Vector2i=f.terrain_cache_pixels_for(Vector2(1200,1000),3.0,"cinematic")
	assert(cap.x*cap.y<=2010000 and cap.x>=1200 and cap.y>=1000)
	var normal:Vector2=f.size
	f.visual_quality="balanced"
	var probes:int=f.terrain_transform_probes
	for i in range(20):assert(f.terrain_cache_pixels()==f.terrain_cache_pixels_for(normal,1.0,"balanced"))
	assert(f.terrain_transform_probes==probes)
	f.visual_quality="cinematic"
	assert(f.terrain_cache_pixels()==f.terrain_cache_pixels_for(normal,maxf(absf(f.get_screen_transform().get_scale().x),absf(f.get_screen_transform().get_scale().y)),"cinematic"))
	assert(f.terrain_transform_probes==probes+1)
	var route:PackedVector2Array=f.route_geometry()
	var cell:Vector2i=f.local_cell(f.center(Vector2i(1,1)))
	var surface:Array=f.make_terrain_surface()
	var cache:SubViewport=surface[0];var canvas:Node2D=surface[1]
	f.configure_terrain_surface(cache,canvas,true)
	assert(cache.size==f.terrain_cache_pixels() and canvas.scale.is_equal_approx(Vector2(cache.size)/normal))
	assert(f.size==normal and f.route_geometry()==route and f.local_cell(f.center(Vector2i(1,1)))==cell)
	assert(b.phase=="build" and b.towers.is_empty())
	print("NATIVE_TERRAIN_CACHE_DENSITY PASS bounded cinematic pixel scale, Balanced 1x, unchanged logical geometry and actual surface configuration")
	quit()
