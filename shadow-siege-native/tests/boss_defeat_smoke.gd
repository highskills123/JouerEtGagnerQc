extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	# Step this deterministic dissolve test ourselves; the real-time UI clock
	# may otherwise add an unrelated tick on a busy test worker.
	scene.set_process(false)
	var b=scene.battle;b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("boss");b.spawn("scout")
	var boss:Dictionary=b.enemies[0]
	var scout:Dictionary=b.enemies[1]
	boss.progress=1.7;scout.progress=1.9
	var pos:Vector2=b.point(boss)
	b.hit(boss,100000.0);b.hit(scout,100000.0)
	b.step(0.05);await process_frame
	assert(b.kills==2 and b.defeat_fx.size()==2)
	var big:Dictionary={}
	var small:Dictionary={}
	for ghost in b.defeat_fx:
		if ghost.boss:big=ghost
		else:small=ghost
	assert(big.position==pos and big.duration==b.BOSS_DEFEAT_FX_TIME and small.duration==b.DEFEAT_FX_TIME)
	assert(scene.field.defeat_opacity(big)>0.9)
	b.tick_fx(0.55)
	assert(b.defeat_fx.size()==1 and b.defeat_fx[0].boss)
	assert(scene.field.defeat_opacity(big)>0.0 and scene.field.defeat_opacity(big)<0.5)
	b.tick_fx(0.45);assert(b.defeat_fx.is_empty())
	assert(b.kills==2)
	print("NATIVE_BOSS_DEFEAT PASS actual boss kill triggers extended burst at real location, ordinary dissolve expires separately, no duplicate rewards")
	quit()
