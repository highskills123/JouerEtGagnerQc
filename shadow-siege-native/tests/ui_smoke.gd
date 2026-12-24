extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	assert(scene.catalog.maps.size()==25)
	for m in scene.catalog.maps:
		assert(m.waveQueues.size()==int(m.waves))
		for q in m.waveQueues:
			assert(not q.is_empty())
			for enemy in q:
				assert(scene.catalog.enemies.has(enemy))
	scene.show_realms()
	await process_frame
	scene.start(0)
	await process_frame
	assert(scene.field.size.x>0.0 and scene.field.size.y>0.0)
	var e:=InputEventScreenTouch.new()
	e.pressed=true
	e.position=scene.field.center(Vector2(1,1))
	scene.field._gui_input(e)
	assert(scene.battle.towers.size()==1)
	scene.launch.pressed.emit()
	assert(scene.battle.wave==1)
	assert(scene.battle.phase=="wave")
	scene.confirm_leave()
	await process_frame
	assert(scene.paused and scene.battle!=null)
	var dialog:ConfirmationDialog
	for c in scene.get_children():
		if c is ConfirmationDialog:dialog=c
	assert(dialog!=null)
	dialog.canceled.emit()
	await process_frame
	assert(not scene.paused and scene.battle!=null)
	scene.confirm_leave()
	await process_frame
	for c in scene.get_children():
		if c is ConfirmationDialog:dialog=c
	dialog.confirmed.emit()
	await process_frame
	assert(scene.battle==null)
	print("NATIVE_SIEGE_UI PASS catalog and actual scene, touch placement, start and menu return")
	quit()
