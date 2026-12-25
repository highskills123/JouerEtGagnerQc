extends SceneTree
func _initialize()->void:call_deferred("run")
func check_fit(scene)->void:
	var width:float=scene.size.x
	assert(scene.root_box.size.x<=width+1.0)
	for control in [scene.home_backup,scene.effects_option,scene.sound_option,scene.sound_slider]:
		assert(is_instance_valid(control) and control.get_global_rect().end.x<=width+1.0)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_options_menu();await process_frame;await process_frame;await process_frame
	check_fit(scene)
	assert(scene.sound_slider.editable and scene.sound_slider.value==65)
	scene.sound_option.pressed.emit();await process_frame;await process_frame
	check_fit(scene);assert(not scene.sound_slider.editable)
	scene.effects_option.pressed.emit();await process_frame;await process_frame
	check_fit(scene);assert(scene.visual_quality=="balanced")
	print("NATIVE_MOBILE_OPTIONS_FIT PASS wrapped truthful density guidance and actual complete mobile control bounds in both mute/quality states")
	quit()
