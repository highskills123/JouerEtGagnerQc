extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var stable:String=scene.campaign.export_backup()
	assert(find_button(scene,"CUSTOM GAMES")==null) # keep Home uncluttered
	scene.home_modes.pressed.emit();await process_frame;await process_frame
	var custom:=find_button(scene,"CUSTOM GAMES");assert(custom!=null and custom.is_visible_in_tree() and scene.get_viewport_rect().encloses(custom.get_global_rect()))
	assert(find_button(scene,"RANKED PVP")!=null and scene.home_training_hall.is_visible_in_tree())
	custom.pressed.emit();await process_frame;await process_frame
	assert(scene.custom_games_open and scene.battle==null)
	var lab:=find_button(scene,"SHARED SIEGE • PRIVATE LOCAL TEST");assert(lab!=null and scene.get_viewport_rect().encloses(lab.get_global_rect()))
	lab.pressed.emit();await process_frame;await process_frame
	assert(is_instance_valid(scene.shared_lobby) and not scene.shared_lobby.in_match and scene.shared_lobby.connect_button.visible and scene.shared_lobby.two_button.disabled)
	assert(scene.get_viewport_rect().encloses(scene.shared_lobby.connect_button.get_global_rect()))
	scene.handle_native_back();await process_frame;assert(scene.custom_games_open)
	scene.handle_native_back();await process_frame;assert(find_button(scene,"CUSTOM GAMES")!=null and find_button(scene,"RANKED PVP")!=null)
	assert(scene.campaign.export_backup()==stable)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_SHARED_ENTRY PASS actual clean Home/Adventure/custom screen path and local-only shared lab Back, campaign unchanged")
	quit()
