extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	await process_frame
	assert(scene.home_training.size()==4)
	for b in [scene.home_play,scene.home_browse,scene.home_collection]+scene.home_training:
		assert(b.is_visible_in_tree() and not b.disabled)
		assert(b.size.y>=72 and b.size.x>150)
		assert(b.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	assert(scene.home_play.size.x>scene.home_browse.size.x and scene.home_play.size.y>scene.home_browse.size.y)
	assert(scene.home_training[0].get_parent()==scene.home_training[1].get_parent())
	assert(scene.home_training[0].get_global_rect().end.x<=scene.home_training[1].get_global_rect().position.x)
	scene.home_training[0].pressed.emit();await process_frame
	assert(scene.storm_trial and scene.battle.hero_id=="yuki")
	scene.show_menu();await process_frame
	scene.home_training[1].pressed.emit();await process_frame
	assert(scene.training and not scene.storm_trial)
	scene.show_menu();await process_frame
	scene.home_training[2].pressed.emit();await process_frame
	assert(scene.jade_trial and scene.battle.hero_id=="ren")
	scene.show_menu();await process_frame
	scene.home_training[3].pressed.emit();await process_frame
	assert(scene.mirror_trial and scene.battle.hero_id=="akira")
	scene.show_menu();await process_frame
	scene.home_collection.pressed.emit();await process_frame
	assert(scene.collection_buttons.size()>0)
	scene.show_menu();await process_frame
	scene.home_play.pressed.emit();await process_frame
	assert(scene.battle and not scene.training)
	print("NATIVE_HOME PASS featured primary play, compact touch rows, four training routes and collection")
	quit()
