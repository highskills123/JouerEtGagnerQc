extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://frostspire-trial-%d.json" % Time.get_ticks_usec()
	scene.frostspire_journal=load("res://scripts/training.gd").new(path)
	scene.show_training_hall();await process_frame
	assert(scene.training_hall_buttons.size()==15)
	scene.training_hall_buttons[15].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.frostspire_trial and b.hero_id=="yuki" and b.towers.size()==3)
	for cell in [Vector2i(1,3),Vector2i(3,3),Vector2i(3,4),Vector2i(5,4),Vector2i(5,3),Vector2i(5,2)]:
		assert(b.place(cell,"prism"));assert(b.set_priority(cell,"boss"))
	for cell in [Vector2i(1,2),Vector2i(3,1),Vector2i(5,1),Vector2i(7,3),Vector2i(7,4)]:
		assert(b.place(cell,"spirit"));assert(b.set_priority(cell,"boss"))
	assert(b.place(Vector2i(3,6),"frost"))
	assert(b.begin_wave())
	for i in range(10000):
		b.step(0.05)
		if b.phase!="wave":break
	print("FROSTSPIRE_TRIAL_RESULT ",b.phase," lives=",b.lives," boss=",b.monarchs_defeated," wards=",b.crystal_wards_broken)
	assert(b.phase=="won" and b.lives==15 and b.monarchs_defeated==1 and b.crystal_wards_broken>=1)
	assert(scene.frostspire_journal.clears==1 and scene.frostspire_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.frostspire_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	print("NATIVE_FROSTSPIRE_TRIAL PASS real boss, wards, perfect shrine and independent record")
	quit()
