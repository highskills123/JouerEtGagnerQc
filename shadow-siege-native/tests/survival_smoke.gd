extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://survival-test-%d.json" % Time.get_ticks_usec()
	scene.survival_record=load("res://scripts/survival_record.gd").new(path)
	scene.home_modes.pressed.emit();await process_frame;scene.home_survival.pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.survival_mode and b.survival and b.map.waves==200 and b.gold==420)
	assert(b.wave_queue(1).size()==10 and b.wave_queue(200).size()==71)
	assert("boss" in b.wave_queue(5) and "tempest" in b.wave_queue(18) and "glassmender" in b.wave_queue(58))
	var count:=0
	for row in b.next_wave_intel():count+=int(row.count)
	assert(count==10)
	assert(b.place(Vector2i(1,1),"blade") and b.place(Vector2i(2,1),"spirit") and b.place(Vector2i(3,1),"frost"))
	assert(b.begin_wave())
	for i in range(6000):
		b.step(0.05)
		if b.phase!="wave":break
	assert(b.phase=="build" and b.wave==1 and b.lives==15)
	assert(scene.survival_record.best==1)
	assert(b.begin_wave() and b.queue.size()==12)
	b.lives=0;b.step(0.01)
	assert(b.phase=="lost" and "SURVIVAL" in scene.title_label.text)
	assert(scene.campaign.export_backup()==before and scene.survival_record.best==1)
	assert(load("res://scripts/survival_record.gd").new(path).best==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_SURVIVAL PASS procedural waves, actual wave 1 clear, wave 2, boss schedule, no campaign mutation")
	quit()
