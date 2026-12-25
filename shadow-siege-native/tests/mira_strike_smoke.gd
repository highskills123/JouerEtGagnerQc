extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.chosen_hero="mira";scene.start(0);await process_frame
	var b=scene.battle
	assert(scene.hero_portrait("mira")==scene.field.hero_texture() and scene.skill_button.icon==scene.field.hero_texture())
	assert(b.mira_pose()==0 and scene.field.hero_attack_texture().resource_path.ends_with("mira-hd-0.webp"))
	assert(b.begin_wave());b.queue.clear();b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=2.0;e.freeze=5.0
	b.step(.01)
	assert(b.mira_pose()==2 and e.hp<1000 and not b.mira_strike_fx().is_empty())
	assert(scene.field.hero_attack_texture().resource_path.ends_with("mira-hd-2.webp"))
	var hp:float=e.hp
	b.step(.15);assert(b.mira_pose()==3 and scene.field.hero_attack_texture().resource_path.ends_with("mira-hd-3.webp"))
	b.step(.20);assert(b.mira_pose()==0)
	while b.hero_attack_cd>.18:b.step(.03)
	assert(b.mira_pose()==1 and scene.field.hero_attack_texture().resource_path.ends_with("mira-hd-1.webp") and e.hp==hp)
	while b.mira_strike_fx().is_empty():b.step(.025)
	assert(b.mira_pose()==2 and e.hp<hp)
	for tex in scene.field.MIRA_STRIKE:
		var im:Image=tex.get_image()
		if im.is_compressed():im.decompress()
		assert(tex.get_width()==768 and tex.get_height()==768 and im.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_MIRA_STRIKE PASS distinct four tidal trident poses, actual normal damage and cooldown preserved")
	quit()
