extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(4):assert(scene.campaign.record_win(i,15,15))
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.place(Vector2i(1,1),"tide"))
	var t:Dictionary=b.towers[0]
	assert(scene.guardian_portrait("tide")==scene.field.guardian_texture("tide"))
	assert(b.tide_pose(t)==0 and scene.field.guardian_attack_texture(t).resource_path.ends_with("tide-hd-0.webp"))
	assert(b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("scout");b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=1.;e.freeze=5.
	var other:Dictionary=b.enemies[1];other.hp=1000;other.progress=1.5;other.freeze=5.
	b.step(.01)
	assert(b.tide_pose(t)==2 and e.hp<1000 and e.slow>0 and other.hp<1000 and other.slow>0 and not b.tide_pulse(t).is_empty())
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("tide-hd-2.webp"))
	b.step(.20);assert(b.tide_pose(t)==3 and scene.field.guardian_attack_texture(t).resource_path.ends_with("tide-hd-3.webp"))
	b.step(.24);assert(b.tide_pose(t)==0)
	var old_hp:float=e.hp
	while t.cooldown>.18:b.step(.05)
	assert(b.tide_pose(t)==1 and scene.field.guardian_attack_texture(t).resource_path.ends_with("tide-hd-1.webp"))
	assert(e.hp==old_hp)
	while t.cooldown>0.001 and b.tide_pulse(t).is_empty():b.step(.025)
	assert(b.tide_pose(t)==2 and e.hp<old_hp)
	print("NATIVE_TIDE_CAST PASS four real poses, real two-target water pulse and slow, normal cooldown unchanged")
	quit()
