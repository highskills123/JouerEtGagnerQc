extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [0,1,3,16,21]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var f=scene.field
		var b=scene.battle
		var key:String="sakura" if realm==0 else ("frost" if realm==3 else ("ember" if realm==16 else ("tide" if realm==21 else "default")))
		assert(f.realm_portal_key==key and f.realm_portal_art.get_size()==Vector2(768,768))
		if realm!=0:continue
		assert(f.realm_portal_art.resource_path.ends_with("sakura-portal-landmark-hd.webp"))
		var img:Image=f.realm_portal_art.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.y>500)
		assert(f.gate_pulse_color()==Color("#ffd0ef") and f.gate_badges().size()==2)
		assert(b.begin_wave())
		b.step(.11);assert(b.enemies.size()==1 and b.enemies[0].lane==0 and b.gate_spawn_pulses.has(0))
		b.tick_fx(.5);b.spawn_timer=.01;b.step(.02)
		assert(b.enemies[-1].lane==1 and b.gate_spawn_pulses.has(1))
	print("NATIVE_SAKURA_PORTAL_ART PASS original torii portal, actual opening map two-lane spawn and blossom pulse")
	quit()
