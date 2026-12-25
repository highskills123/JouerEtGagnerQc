extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field
	assert(is_instance_valid(f.static_display) and f.static_display.get_parent()==f)
	assert(f.static_display.show_behind_parent and f.static_display.mouse_filter==Control.MOUSE_FILTER_IGNORE)
	assert(not f.retained_terrain_ready())
	# Structural test with a small disposable texture; actual graphical
	# SubViewport rendering is asserted separately on installed Android.
	var image:=Image.create(4,4,false,Image.FORMAT_RGBA8)
	image.fill(Color.GOLD)
	var texture:=ImageTexture.create_from_image(image)
	f.set_retained_terrain_texture(texture)
	f.static_signature=f.static_cache_signature()
	f.static_ready=true
	assert(f.retained_terrain_ready())
	assert(f.static_display.position==Vector2.ZERO and f.static_display.size.is_equal_approx(f.size) and f.static_display.texture==texture)
	var b=scene.battle
	assert(b.begin_wave() and not f.retained_terrain_ready())
	f.static_signature=f.static_cache_signature()
	assert(f.retained_terrain_ready())
	f.size+=Vector2(40,40)
	assert(not f.retained_terrain_ready())
	f.set_retained_terrain_texture(null)
	assert(not f.static_display.visible and not f.retained_terrain_ready())
	print("NATIVE_RETAINED_TERRAIN PASS behind-field layer, noninteractive exact geometry and phase/resize fallback")
	quit()
