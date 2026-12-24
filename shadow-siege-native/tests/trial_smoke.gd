extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var before:String=scene.campaign.export_backup()
	var journal_path:="user://trial-test-%d.json" % Time.get_ticks_usec()
	scene.training_journal=load("res://scripts/training.gd").new(journal_path)
	scene.start(5,true)
	await process_frame
	var b=scene.battle
	assert(scene.training and b.hero_id=="yuki" and b.towers.size()==2)
	assert(b.map.waves==1 and scene.catalog.maps[5].waves==15)
	for cell in [Vector2i(4,1),Vector2i(4,4),Vector2i(5,5),Vector2i(7,4),Vector2i(7,2)]:
		assert(b.place(cell,"spirit"))
	assert(b.begin_wave())
	for tick in range(6000):
		for e in b.enemies:
			if e.eclipse_charge>0 and b.skill_cd==0:
				b.cast(Vector2i(b.point(e).round()))
		b.step(0.05)
		if b.phase!="wave":break
	assert(b.phase=="won" and b.lives==15 and b.wards_interrupted==1)
	assert(scene.campaign.export_backup()==before)
	assert("TRIAL COMPLETE" in scene.title_label.text)
	assert(scene.training_journal.clears==1 and scene.training_journal.perfect==1)
	scene._battle_finished(true)
	assert(scene.training_journal.clears==1)
	var restored=load("res://scripts/training.gd").new(journal_path)
	assert(restored.clears==1 and restored.perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(journal_path))
	print("NATIVE_TRIAL PASS Eclipse practice victory, ward interrupt, 15/15, campaign unchanged")
	quit()
