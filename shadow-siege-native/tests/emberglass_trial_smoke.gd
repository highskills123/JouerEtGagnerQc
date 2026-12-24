extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://emberglass-trial-%d.json" % Time.get_ticks_usec()
	scene.emberglass_journal=load("res://scripts/training.gd").new(path)
	scene.show_training_hall();await process_frame
	assert(scene.training_hall_buttons.size()==16)
	scene.training_hall_buttons[16].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.emberglass_trial and b.hero_id=="akira" and b.towers.size()==3)
	for cell in [Vector2i(0,4),Vector2i(2,2),Vector2i(3,4),Vector2i(3,2),Vector2i(5,2),Vector2i(6,2),Vector2i(6,5),Vector2i(7,5)]:
		assert(b.place(cell,"flame"));assert(b.set_priority(cell,"boss"))
	for cell in [Vector2i(2,3),Vector2i(3,3),Vector2i(5,3),Vector2i(6,3),Vector2i(7,0)]:
		assert(b.place(cell,"cinderblade"));assert(b.set_priority(cell,"boss"))
	assert(b.begin_wave())
	for i in range(10000):
		b.step(0.05)
		if b.phase!="wave":break
	print("EMBERGLASS_TRIAL_RESULT ",b.phase," lives=",b.lives," boss=",b.rime_dragons_defeated," breaths=",b.rime_breaths_broken)
	assert(b.phase=="won" and b.lives==15 and b.rime_dragons_defeated==1 and b.rime_breaths_broken==2)
	assert(scene.emberglass_journal.clears==1 and scene.emberglass_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.emberglass_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	print("NATIVE_EMBERGLASS_TRIAL PASS tactical fire kit, real interruptions, campaign-independent perfect record")
	quit()
