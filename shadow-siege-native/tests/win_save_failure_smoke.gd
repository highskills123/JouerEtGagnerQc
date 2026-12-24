extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var root_path:="user://missing-campaign-dir-%d" % Time.get_ticks_usec()
	var path:=root_path+"/campaign.json"
	var checkpoint_path:="user://save-failure-checkpoint-%d.json" % Time.get_ticks_usec()
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(checkpoint_path)
	var campaign_script=load("res://scripts/campaign.gd")
	scene.campaign=campaign_script.new(25,path)
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.place(Vector2i(4,3),"spirit") and b.place(Vector2i(2,3),"blade"))
	for wave in range(1,int(b.map.waves)+1):
		for cell in [Vector2i(5,3),Vector2i(4,4),Vector2i(5,4),Vector2i(4,2),Vector2i(7,2),Vector2i(5,2),Vector2i(7,3),Vector2i(8,2)]:
			if b.gold>=125:b.place(cell,"spirit")
		for t in b.towers:
			if b.gold>=300:b.upgrade(t.cell)
		assert(b.begin_wave())
		for tick in range(40000):
			if b.phase!="wave":break
			if b.skill_cd<=0 and not b.enemies.is_empty():b.cast(Vector2i(b.point(b.enemies[0]).round()))
			b.step(0.05)
		if b.phase=="lost":break
	await process_frame
	assert(b.phase=="won" and is_instance_valid(scene.result_overlay))
	assert(scene.campaign.unlocked==1 and scene.campaign.stars(0)==0 and scene.result_next==null and scene.result_unlocks==null)
	assert("not saved" in scene.title_label.text and scene.checkpoint.exists())
	var restored=scene.checkpoint.restore_checkpoint(scene.catalog,1)
	assert(restored and restored.wave==9 and restored.towers.size()>0)
	scene.result_home.pressed.emit();await process_frame
	assert("RESUME" in scene.home_play.text and "W10" in scene.home_play.text)
	scene.home_play.pressed.emit();await process_frame
	assert(scene.battle.wave==9 and scene.battle.phase=="build" and scene.campaign.stars(0)==0)
	assert(scene.checkpoint.discard())
	print("NATIVE_WIN_SAVE_FAILURE PASS actual completed battle with failed campaign write preserves last preparation")
	quit()
