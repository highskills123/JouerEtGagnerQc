extends SceneTree
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await settle()
	scene.home_modes.pressed.emit();await settle()
	var view:Rect2=scene.get_viewport_rect()
	assert(not scene.mode_extras_open and scene.mode_extra_nodes.all(func(n):return not n.visible) and scene.mode_primary_cards.size()==3)
	for card in scene.mode_primary_cards:
		assert(card.size.y>=180 and view.encloses(card.get_global_rect()) and card.get_node("ModeCardArt") is TextureRect and card.get_node("ModeCardArt").texture!=null)
	assert(view.encloses(scene.mode_extras_button.get_global_rect()) and scene.home_training_hall.visible)
	scene.mode_extras_button.pressed.emit();await settle()
	assert(scene.mode_extras_open and scene.mode_extra_nodes.all(func(n):return n.visible))
	assert(view.encloses(scene.home_crossroads.get_global_rect()) and view.encloses(scene.mode_extras_button.get_global_rect()) and view.encloses(scene.home_training[1].get_global_rect()))
	scene.adventure_difficulty_buttons.siege.pressed.emit();assert(scene.chosen_difficulty=="siege")
	scene.mode_extras_button.pressed.emit();await settle()
	assert(not scene.mode_extras_open and scene.chosen_difficulty=="siege")
	scene.mode_primary_cards[1].pressed.emit();await settle();assert(is_instance_valid(scene.vanguard_lobby))
	scene.queue_free();await settle()
	print("NATIVE_MODE_HUB PASS three large illustrated primary cards, collapsed secondary choices, real extra difficulty/shortcut UI and direct Vanguard entry")
	quit()
