extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(4):assert(scene.campaign.record_win(i,15,15))
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.place(Vector2i(1,1),"etcher"))
	var t:Dictionary=b.towers[0]
	assert(scene.guardian_portrait("etcher")==scene.field.guardian_texture("etcher"))
	assert(b.etcher_pose(t)==0 and scene.field.guardian_attack_texture(t).resource_path.ends_with("etcher-hd-0.webp"))
	assert(b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("opal")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=1.;e.freeze=5.
	b.step(.01)
	assert(b.etcher_pose(t)==2 and e.hp<1000 and e.etcher_time>0 and not b.opal_warded(e) and not b.etcher_pulse(t).is_empty())
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("etcher-hd-2.webp"))
	b.step(.15);assert(b.etcher_pose(t)==3 and scene.field.guardian_attack_texture(t).resource_path.ends_with("etcher-hd-3.webp"))
	b.step(.20);assert(b.etcher_pose(t)==0)
	var old_hp:float=e.hp
	while t.cooldown>.18:b.step(.05)
	assert(b.etcher_pose(t)==1 and scene.field.guardian_attack_texture(t).resource_path.ends_with("etcher-hd-1.webp"))
	assert(e.hp==old_hp)
	while t.cooldown>0.001 and b.etcher_pulse(t).is_empty():b.step(.025)
	assert(b.etcher_pose(t)==2 and e.hp<old_hp)
	print("NATIVE_ETCHER_CAST PASS four real poses, directional lunar mark on exact Opal ward strip, normal cooldown unchanged")
	quit()
