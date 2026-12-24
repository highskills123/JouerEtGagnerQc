extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame;await process_frame
	assert(not scene.priority_button.visible and not scene.sell_button.visible and not scene.upgrade_button.visible)
	assert("Tap a free pad" in scene.tower_info.text)
	assert(scene.move_button.visible and scene.skill_button.visible)
	var initial:Rect2=scene.field.get_global_rect()
	var move_rect:Rect2=scene.move_button.get_global_rect()
	var skill_rect:Rect2=scene.skill_button.get_global_rect()
	scene._tile(Vector2i(1,1));await process_frame;await process_frame
	assert(scene.priority_button.visible and scene.sell_button.visible and scene.upgrade_button.visible)
	assert("Lv.1" in scene.tower_info.text and not scene.priority_button.disabled)
	assert(scene.move_button.get_global_rect()==move_rect and scene.skill_button.get_global_rect()==skill_rect)
	assert(scene.field.get_global_rect().position==initial.position and absf(scene.field.get_global_rect().size.y-initial.size.y)<2.0)
	scene.roster_buttons.spirit.pressed.emit();await process_frame;await process_frame
	assert(not scene.priority_button.visible and not scene.sell_button.visible and not scene.upgrade_button.visible)
	assert("Spirit Archer" in scene.tower_info.text and scene.move_button.visible and scene.skill_button.visible)
	assert(scene.field.get_global_rect()==initial)
	print("NATIVE_CONTEXT_HUD PASS contextual controls appear only on selected tower, field remains stable")
	quit()
