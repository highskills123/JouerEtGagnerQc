extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://storm-test-%d.json" % Time.get_ticks_usec()
	scene.storm_journal=load("res://scripts/training.gd").new(path)
	var eclipse_before:int=scene.training_journal.clears
	scene.start(10,true)
	await process_frame
	var b=scene.battle
	assert(scene.storm_trial and b.hero_id=="yuki" and b.towers.size()==2)
	assert(b.map.waves==1 and scene.catalog.maps[10].waves==18)
	for cell in [Vector2i(3,2),Vector2i(3,3),Vector2i(3,5),Vector2i(4,5),Vector2i(4,3),Vector2i(6,3)]:
		assert(b.place(cell,"spirit"))
	for cell in [Vector2i(1,4),Vector2i(4,4),Vector2i(6,2)]:
		assert(b.place(cell,"frost"))
	assert(b.begin_wave())
	for tick in range(6000):
		for e in b.enemies:
			if e.tempest_charge>0 and b.skill_cd==0:b.cast(Vector2i(b.point(e).round()))
		b.step(0.05)
		if b.phase!="wave":break
	print("STORM_RESULT ",b.phase," lives=",b.lives," grounded=",b.tempest_grounded)
	assert(b.phase=="won" and b.lives==15 and b.tempest_grounded==2)
	assert(scene.campaign.export_backup()==before and scene.training_journal.clears==eclipse_before)
	assert(scene.storm_journal.clears==1 and scene.storm_journal.perfect==1)
	scene._battle_finished(true);assert(scene.storm_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_STORM_TRIAL PASS fixed kit, both interruptions, 15/15, independent record and campaign")
	quit()
