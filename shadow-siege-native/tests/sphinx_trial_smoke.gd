extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var campaign_before:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame
	assert("18 TRIALS" in scene.home_training_hall.text)
	scene.home_training_hall.pressed.emit();await process_frame
	assert(scene.training_hall_buttons.size()==18 and scene.training_hall_buttons[29].icon.resource_path.ends_with("opal-cathedral-painted.webp"))
	scene.training_hall_buttons[29].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.training and scene.sphinx_trial and not scene.opal_trial and b.hero_id=="ren" and b.towers.size()==3)
	assert(b.map.name=="Opal Riddle" and b.map.waves==1 and b.map.waveQueues[0][0]=="sphinx")
	for p in [[Vector2i(2,4),"spirit"],[Vector2i(4,3),"etcher"],[Vector2i(2,5),"etcher"],[Vector2i(4,4),"opalspear"]]:
		assert(b.place(p[0],p[1]))
	for t in b.towers:b.upgrade(t.cell)
	assert(b.begin_wave())
	for k in range(8000):
		if b.skill_cd<=0:
			for e in b.enemies:
				if e.type=="sphinx" and e.sphinx_charge>0:
					b.cast(Vector2i(b.point(e).round()));break
		b.step(0.05)
		if b.phase!="wave":break
	assert(b.phase=="won" and b.lives==15 and b.sphinx_rituals_broken==2 and b.sphinx_wards_raised==0)
	assert(scene.sphinx_journal.clears==1 and scene.sphinx_journal.perfect==1 and scene.campaign.export_backup()==campaign_before)
	scene.show_menu();scene.show_training_hall();await process_frame
	scene.training_filter_buttons.perfect.pressed.emit()
	assert(scene.training_hall_buttons[29].visible and not scene.training_hall_buttons[23].visible)
	print("NATIVE_SPHINX_TRIAL PASS real one-wave trial, both riddles interrupted, 15/15 independent perfect and filtered record")
	quit()
