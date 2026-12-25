extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var stable:String=scene.campaign.export_backup();scene.set_process(false)
	scene.show_training_hall();await process_frame
	assert(scene.training_hall_buttons.size()==19 and scene.daily_rotation_catalog().size()==18)
	scene.training_hall_buttons[31].pressed.emit();await process_frame
	var b=scene.battle;assert(scene.rift_trial and b.hero_id=="ren" and b.map.waves==2 and b.towers.size()==2)
	for pair in [[Vector2i(1,3),"blade"],[Vector2i(4,3),"spirit"],[Vector2i(5,3),"flame"],[Vector2i(5,2),"frost"],[Vector2i(7,2),"spirit"]]:assert(b.place(pair[0],pair[1]))
	for w in range(2):
		assert(b.begin_wave())
		for i in range(10000):
			b.step(.05)
			if b.phase!="wave":break
		if b.phase!="build":break
	assert(b.phase=="won" and b.rift_exposed_ids.size()>=4 and scene.rift_journal.clears==1)
	assert(scene.campaign.export_backup()==stable and scene.daily_record.days.is_empty())
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.5).timeout
	print("NATIVE_RIFT_TRIAL PASS actual two-wave tactical trial won, at least four distinct Duelists exposed by overlapping real guardians, no campaign or daily mutation")
	quit()
