extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(9,true);await process_frame;scene.field.set_process(false)
	var f=scene.field;var b=scene.battle
	assert(f.mirror_court and f.realm_portal_key=="mirror" and f.realm_shrine_key=="mirror")
	assert(f.realm_portal_art!=f.realm_shrine_art)
	for art:Texture2D in [f.realm_portal_art,f.realm_shrine_art]:
		assert(art.get_size()==Vector2(768,768))
		var im:=art.get_image()
		if im.is_compressed():im.decompress()
		assert(im.detect_alpha()!=Image.ALPHA_NONE and im.get_pixel(0,0).a<.02)
	assert(f.static_gate_landmark_entries(50).size()==1)
	assert(f.static_gate_landmark_entries(50)[0].gate.get_center().is_equal_approx(f.center(b.path[0])))
	assert(f.static_shrine_entry(50).image.get_center().is_equal_approx(f.center(b.path[-1])))
	assert(f.gate_pulse_color()==Color("#c4aeff"))
	assert(b.begin_wave())
	for i in range(200):
		b.step(.025)
		if not b.gate_spawn_pulses.is_empty() and float(b.gate_spawn_pulses.get(0,0))>0:break
	assert(float(b.gate_spawn_pulses.get(0,0))>0)
	scene.show_menu();await process_frame;scene.campaign.unlocked=10;scene.start(9);await process_frame
	assert(not scene.field.mirror_court and scene.field.realm_portal_key=="default" and scene.field.realm_shrine_key=="default")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_MIRROR_COURT_LANDMARKS PASS original 768px portal and protected shrine, cached true route positions, real spawn pulse and campaign unchanged")
	quit()
