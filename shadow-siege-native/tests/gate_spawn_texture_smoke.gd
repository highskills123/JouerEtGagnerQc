extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field;var b=scene.battle
	var image:Image=f.GATE_SPAWN_PULSE_ART.get_image()
	if image.is_compressed():image.decompress()
	assert(image.get_size()==Vector2i(192,192) and image.get_pixel(96,96).a<0.01)
	assert(image.get_pixel(96,14).a>.4)
	assert(b.gate_spawn_pulses.is_empty())
	assert(b.begin_wave());b.step(.11)
	assert(b.gate_spawn_pulses.has(0))
	var pos:Vector2=f.center(b.path[0])
	var full:Rect2=f.gate_pulse_rect(pos,64,1.0)
	var tail:Rect2=f.gate_pulse_rect(pos,64,0.0)
	assert(full.get_center().is_equal_approx(pos) and tail.get_center().is_equal_approx(pos))
	assert(full.size.is_equal_approx(Vector2.ONE*64*.40))
	assert(tail.size.is_equal_approx(Vector2.ONE*64*1.36))
	b.tick_fx(.5);assert(b.gate_spawn_pulses.is_empty())
	print("NATIVE_GATE_SPAWN_TEXTURE PASS transparent original motif, exact expansion, real gate event and expiry")
	quit()
