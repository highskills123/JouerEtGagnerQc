extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	var catalog:Dictionary=scene.catalog
	assert(b.place(Vector2i(2,1),"thunder"))
	assert(scene.field.guardian_attack_texture(b.towers[0]).resource_path.ends_with("thunder-hd-0.webp"))
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	for i in range(4):b.spawn("scout")
	var first:Dictionary=b.enemies[0];var second:Dictionary=b.enemies[1];var third:Dictionary=b.enemies[2];var far:Dictionary=b.enemies[3]
	first.progress=3;second.progress=4.5;third.progress=5.9;far.progress=12
	for e in b.enemies:e.hp=1000;e.freeze=5.0
	var t:Dictionary=b.towers[0]
	b.set_priority(t.cell,"near")
	# Set the first target nearer than its neighbors and still within guardian range.
	assert(is_same(b.target_for(t),first))
	b.step(0.01)
	var damage:=float(catalog.towers.thunder.damage)
	assert(is_equal_approx(first.hp,1000-damage))
	assert(is_equal_approx(second.hp,1000-damage*0.76))
	assert(is_equal_approx(third.hp,1000-damage*0.76*0.76))
	assert(far.hp==1000 and b.attack_fx.size()==3)
	assert(b.thunder_pose(t)==2 and scene.field.guardian_attack_texture(t).resource_path.ends_with("thunder-hd-2.webp"))
	assert(b.attack_fx[0].kind=="thunder_cast" and b.attack_fx[1].kind=="thunder_jump" and b.attack_fx[2].kind=="thunder_jump")
	b.step(.15);assert(b.thunder_pose(t)==3)
	b.step(.20);assert(b.thunder_pose(t)==0)
	while t.cooldown>.18:b.step(.05)
	assert(b.thunder_pose(t)==1)
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("thunder-hd-1.webp"))
	assert(scene.guardian_portrait("thunder")==scene.field.guardian_texture("thunder"))
	print("NATIVE_THUNDER_CAST PASS actual direct shot, two chained hits, decaying damage, range and unique targets")
	quit()
