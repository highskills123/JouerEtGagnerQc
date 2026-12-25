extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.chosen_difficulty="siege";scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(not b.alternate_path.is_empty() and b.begin_wave())
	b.spawn("scout",0);assert(b.boss_arrivals.is_empty())
	b.spawn("boss",0);b.spawn("sphinx",1)
	assert(b.boss_arrivals.size()==2)
	for i in range(2):
		var arrival:Dictionary=b.boss_arrivals[i]
		var e:Dictionary=b.enemies[i+1]
		assert(arrival.id==e.id and arrival.lane==i and arrival.position==b.point(e))
		assert(e.hp==e.max_hp and e.progress==0.0)
	assert(b.boss_arrivals[0].position==b.path[0] and b.boss_arrivals[1].position==b.alternate_path[0])
	var key:Array=f.visual_state_key();b.tick_fx(.2)
	assert(f.visual_state_key()!=key and b.boss_arrivals.size()==2 and b.attack_fx.is_empty())
	b.tick_fx(.7);assert(b.boss_arrivals.is_empty() and b.attack_fx.is_empty())
	print("NATIVE_BOSS_GATE_BURST PASS real two-lane boss spawn coordinates only, bounded expiry and unchanged health/attack state")
	quit()
