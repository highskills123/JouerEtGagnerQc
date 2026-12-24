extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(11):assert(scene.campaign.record_win(i,15,15))
	scene.chosen_difficulty="siege";scene.start(11);await process_frame
	var b=scene.battle
	b.wave=3
	scene.update_hud()
	var predicted:Array[int]=b.upcoming_lane_counts()
	assert(predicted[0]>predicted[1] and predicted[0]+predicted[1]==b.wave_queue(4).size())
	assert("Next: Gate A %d • Gate B %d" % [predicted[0],predicted[1]] in scene.training_hint())
	assert(b.begin_wave());b.step(.15)
	var active:Array[int]=b.active_lane_counts()
	var remaining:Array[int]=b.upcoming_lane_counts()
	assert(active[0]==1 and active[1]==0 and remaining[0]==predicted[0]-1 and remaining[1]==predicted[1])
	assert("Gate A 1 (+%d)" % remaining[0] in scene.training_hint())
	assert(remaining[0]+remaining[1]==b.queue.size())
	print("NATIVE_GATE_FORECAST PASS precise planned attackers, remaining queue and live counts agree with actual spawning")
	quit()
