extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle;b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("scarab");var e:Dictionary=b.enemies[0]
	var frames:Dictionary={}
	for i in range(60):
		b.step(0.025)
		frames[scene.field.enemy_walk_frame(e)]=true
	assert(frames.size()==4 and scene.field.scarab_recharge_fraction(e)==-1.0)
	for tex in scene.field.SCARAB_WALK:
		var img:Image=tex.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and tex.get_width()==640)
	assert(scene.enemy_portrait("scarab")==scene.field.enemy_texture("scarab"))
	e.shield=e.max_shield*0.25;e.shell_delay=0.0
	assert(is_equal_approx(scene.field.scarab_recharge_fraction(e),0.25))
	b.update_shell(e,0.5)
	assert(is_equal_approx(scene.field.scarab_recharge_fraction(e),0.375))
	e.burn=1.0
	var shield:float=e.shield
	b.update_shell(e,0.5)
	assert(scene.field.scarab_recharge_fraction(e)==-1.0 and e.shield==shield)
	e.burn=0.0;e.repair_block=1.0
	assert(scene.field.scarab_recharge_fraction(e)==-1.0)
	e.repair_block=0.0
	assert(scene.field.scarab_recharge_fraction(e)>0.0)
	e.shield=e.max_shield
	assert(scene.field.scarab_recharge_fraction(e)==-1.0)
	print("NATIVE_SCARAB_WALK PASS four painted gait frames, actual segmented shield charge and real burn/repair block cancellation")
	quit()
