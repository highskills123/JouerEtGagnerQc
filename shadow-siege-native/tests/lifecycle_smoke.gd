extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.start(0)
	await process_frame
	scene.launch.pressed.emit()
	assert(scene.battle.phase=="wave")
	scene.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert(scene.paused)
	assert(scene.pause_button.text=="RESUME")
	var time_before:float=scene.battle.elapsed
	scene.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await process_frame
	assert(scene.paused and scene.battle.elapsed==time_before and scene.pause_button.text=="RESUME")
	scene.pause_button.pressed.emit()
	assert(not scene.paused and scene.pause_button.text=="PAUSE")
	print("NATIVE_LIFECYCLE PASS explicit resume after background")
	quit()
