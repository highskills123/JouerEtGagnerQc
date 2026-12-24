extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(28,true);await process_frame
	var b=scene.battle
	var forecast:Dictionary={}
	for row in b.next_wave_intel():forecast[row.type]=row.lanes
	assert(forecast.has("swift") and forecast.swift==[1,1])
	scene.scout_button.pressed.emit();await process_frame
	assert("Gate A 1 / Gate B 1" in scene.scout_cards.swift.stats.text)
	scene.scout_dialog.confirmed.emit();await process_frame
	assert(b.begin_wave())
	# Simulated actual queue spawns; a summons on its parent's lane must
	# not shift later queue spawn alternation.
	var counts:Dictionary={}
	for kind in b.queue.duplicate():
		b.spawn(kind)
		var e:Dictionary=b.enemies.back()
		if not counts.has(kind):counts[kind]=[0,0]
		counts[kind][e.lane]+=1
		if b.wave_spawn_index==2:b.spawn("splinter",e.lane)
	assert(counts==forecast)
	var lanes:Array=b.active_lane_counts()
	assert(lanes==[4,5])
	assert("Gate A 4" in scene.training_hint() and "Gate B 5" in scene.training_hint())
	print("NATIVE_CROSSROADS_LANE_SCOUT PASS deterministic lane forecast and live counts unaffected by summoned foe")
	quit()
