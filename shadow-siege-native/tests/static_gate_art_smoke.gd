extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [0,3,16,21,1]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var b=scene.battle
		var f=scene.field
		var key:String=f.static_cache_signature()
		var unit:=64.0
		var entries:Array[Dictionary]=f.static_gate_landmark_entries(unit)
		assert(entries.size()==2)
		for i in range(2):
			var at:Vector2=f.center(b.path[0] if i==0 else b.alternate_path[0])
			assert(entries[i].gate==f.landmark_rect(at,unit))
			assert(entries[i].shadow==f.contact_shadow_rect(at+Vector2(0,unit*.43*.34),unit*.43,.38))
		assert(b.begin_wave())
		var wave:String=f.static_cache_signature()
		assert(key!=wave and f.static_gate_landmark_entries(unit)==entries)
		b.step(.11)
		assert(b.gate_spawn_pulses.has(0) and f.static_gate_landmark_entries(unit)==entries and f.static_cache_signature()==wave)
		b.tick_fx(.5);b.spawn_timer=.01;b.step(.02)
		assert(b.gate_spawn_pulses.has(1) and f.static_gate_landmark_entries(unit)==entries)
	scene.chosen_difficulty="normal";scene.start(0);await process_frame
	assert(scene.field.static_gate_landmark_entries(64).size()==1)
	print("NATIVE_STATIC_GATE_ART PASS exact painted gate/shadow geometry for 1/2 real lanes, unchanged live spawn events")
	quit()
