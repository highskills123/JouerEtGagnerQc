extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.chosen_difficulty="siege"
	for i in [0,1]:assert(scene.campaign.record_win(i,15,15))
	for realm in [0,1,2]:
		scene.start(realm);await process_frame
		var b=scene.battle
		var badges:Array=scene.field.gate_badges()
		assert(badges.size()==2 and badges[0].label=="A" and badges[1].label=="B")
		assert(badges[0].cell==b.path[0] and badges[1].cell==b.alternate_path[0] and badges[0].color!=badges[1].color)
		var expected:Array[int]=b.upcoming_lane_counts()
		assert(expected[0]+expected[1]==b.wave_queue(1).size())
		assert("Next: Gate A %d • Gate B %d" % [expected[0],expected[1]] in scene.training_hint())
		assert(b.begin_wave())
		b.queue.clear();b.spawn("scout");b.spawn("swift");b.spawn("shield")
		assert("Gate A 2" in scene.training_hint() and "Gate B 1" in scene.training_hint())
	scene.chosen_difficulty="normal";scene.start(0);await process_frame
	assert(scene.field.gate_badges().is_empty())
	print("NATIVE_GATE_BADGES PASS A/B identities and actual live threat counts for three Siege maps")
	quit()
