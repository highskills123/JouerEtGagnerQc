extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(4):assert(scene.campaign.record_win(i,15,15))
	scene.start(0);await process_frame;await process_frame;scene.set_process(false)
	var b=scene.battle
	var open_size:Vector2=scene.field_view.size
	scene.roster_buttons.frost.pressed.emit();scene.cycle_roster_filter()
	scene.roster_scroll.scroll_horizontal=300
	await process_frame
	var offset:int=scene.roster_scroll.scroll_horizontal
	var before_gold:int=b.gold
	assert(offset>0 and not scene.roster_collapsed)
	scene.roster_toggle_button.pressed.emit();await process_frame;await process_frame;await process_frame
	assert(scene.roster_collapsed and not scene.roster_scroll.visible and not scene.roster_filter_button.visible)
	assert(scene.field_view.size.y>open_size.y+70)
	assert(b.selected_type=="frost" and scene.roster_filter=="affordable" and b.gold==before_gold)
	assert(scene.launch.is_visible_in_tree() and scene.skill_button.is_visible_in_tree() and scene.move_button.is_visible_in_tree())
	scene._tile(Vector2i(1,1));await process_frame
	assert(b.tower_at(Vector2i(1,1)).type=="frost" and b.gold<before_gold)
	assert(scene.upgrade_button.visible and scene.sell_button.visible)
	scene.roster_toggle_button.pressed.emit();await process_frame;await process_frame;await process_frame;await process_frame
	assert(not scene.roster_collapsed and scene.roster_scroll.visible and scene.roster_filter_button.visible)
	assert(scene.roster_scroll.scroll_horizontal==offset and scene.roster_buttons.size()==33)
	assert(b.tower_at(Vector2i(1,1)).type=="frost" and b.selected_type=="frost")
	assert(scene.field_view.size.is_equal_approx(open_size))
	scene.launch.pressed.emit();assert(b.phase=="wave")
	scene.roster_toggle_button.pressed.emit();await process_frame;await process_frame
	assert(b.phase=="wave" and scene.roster_collapsed and scene.skill_button.visible)
	scene.show_menu();scene.start(0);await process_frame
	assert(not scene.roster_collapsed and scene.roster_scroll.visible)
	print("NATIVE_ROSTER_DRAWER PASS optional focus viewport, preserved selection/filter/scroll, real deployment and live wave")
	quit()
