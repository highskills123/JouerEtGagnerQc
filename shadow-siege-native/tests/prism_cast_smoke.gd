extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.place(Vector2i(1,1),"prism"))
	var t:Dictionary=b.towers[0]
	assert(b.prism_pose(t)==0 and scene.field.guardian_attack_texture(t).resource_path.ends_with("prism-scribe-painted.webp"))
	assert(b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("shield")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.shield=1000;e.progress=1.;e.freeze=5.
	b.step(.01)
	assert(b.prism_pose(t)==2 and e.shield<1000 and not b.prism_pulse(t).is_empty())
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("prism-cast-2.webp"))
	b.step(.15);assert(b.prism_pose(t)==3 and scene.field.guardian_attack_texture(t).resource_path.ends_with("prism-cast-3.webp"))
	b.step(.20);assert(b.prism_pose(t)==0)
	var old_shield:float=e.shield
	while t.cooldown>.18:b.step(.05)
	assert(b.prism_pose(t)==1 and scene.field.guardian_attack_texture(t).resource_path.ends_with("prism-cast-1.webp"))
	assert(e.shield==old_shield)
	while t.cooldown>0.001 and b.prism_pulse(t).is_empty():b.step(.025)
	assert(b.prism_pose(t)==2 and e.shield<old_shield)
	print("NATIVE_PRISM_CAST PASS four real poses, directional beam at exact shield impact, normal cooldown unchanged")
	quit()
