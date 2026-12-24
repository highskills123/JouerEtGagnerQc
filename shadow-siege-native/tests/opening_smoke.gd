extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var path:="user://opening-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,path)
	var before:String=scene.campaign.export_backup()
	scene.start(0);await process_frame
	assert(scene.guided_opening and "1 •" in scene.title_label.text)
	scene._tile(Vector2i(1,1));assert("2 •" in scene.title_label.text)
	scene.move_button.pressed.emit();assert("road tile" in scene.title_label.text)
	scene._tile(Vector2i(1,2));assert("2 •" in scene.title_label.text)
	scene.launch.pressed.emit();assert("3 •" in scene.title_label.text)
	scene.skill_button.pressed.emit();assert("skill area" in scene.title_label.text)
	scene._tile(Vector2i(8,7));assert(scene.mode=="skill" and "skill area" in scene.title_label.text)
	scene.skill_button.pressed.emit();assert("3 •" in scene.title_label.text)
	scene.pause_button.pressed.emit();assert("paused" in scene.title_label.text)
	scene.pause_button.pressed.emit();assert("3 •" in scene.title_label.text)
	assert(scene.campaign.export_backup()==before)
	scene.show_menu();scene.start(0,false,true);assert(not scene.guided_opening)
	print("NATIVE_OPENING PASS nonblocking action hints, move/skill modes, pause and independent survival")
	quit()
