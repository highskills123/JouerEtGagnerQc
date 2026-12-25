extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.chosen_hero="yuki";scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(b.hero_id=="yuki" and b.begin_wave());b.spawn("scout")
	var e:Dictionary=b.enemies[-1];e.progress=2.3;var hp:float=e.hp
	b.launch_ice_shard(e)
	assert(b.ice_shards[0].trace.size()==1)
	for i in range(6):
		e.progress+=.035
		b.update_ice_shards(.015)
		var shard:Dictionary=b.ice_shards[0]
		assert(shard.trace.size()<=4 and shard.trace[-1]==shard.position and e.hp==hp)
		assert(f.projectile_wake_points(shard)[-1]==f.center(shard.position))
		assert(f.projectile_flight_direction(shard).is_equal_approx((f.center(shard.position)-f.center(shard.previous)).normalized()))
		f.visual_quality="balanced";assert(f.projectile_wake_points(shard).is_empty());f.visual_quality="cinematic"
	b.update_ice_shards(1.0)
	assert(b.ice_shards.is_empty() and e.hp<hp and b.attack_fx[-1].kind=="ice_impact")
	print("NATIVE_YUKI_ICE_SHARD_WAKE PASS four actual shard positions, real heading, no pre-impact damage or Balanced effect")
	quit()
