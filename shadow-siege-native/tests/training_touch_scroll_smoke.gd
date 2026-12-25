extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_training_hall();await process_frame;await process_frame
	var scroll:ScrollContainer=scene.training_scroll
	var bounds:=scroll.get_global_rect()
	var origin:=bounds.position+bounds.size*Vector2(0.5,0.82)
	var dest:=bounds.position+bounds.size*Vector2(0.5,0.25)
	var press:=InputEventScreenTouch.new();press.index=0;press.position=origin;press.pressed=true
	assert(scene.handle_training_touch(press))
	var drag:=InputEventScreenDrag.new();drag.index=0;drag.position=dest
	assert(scene.handle_training_touch(drag))
	var release:=InputEventScreenTouch.new();release.index=0;release.position=dest;release.pressed=false
	assert(scene.handle_training_touch(release))
	await process_frame
	assert(scroll.scroll_vertical>0 and scene.training_hall_buttons[5].is_inside_tree())
	assert(scene.training_touch_index==-1)
	scroll.ensure_control_visible(scene.training_hall_buttons[5]);await process_frame
	var point:Vector2=scene.training_hall_buttons[5].get_global_rect().get_center()
	assert(scroll.get_global_rect().has_point(point))
	press.position=point;release.position=point
	assert(scene.handle_training_touch(press) and scene.handle_training_touch(release))
	await process_frame
	assert(scene.training and scene.battle and scene.battle.hero_id=="yuki")
	print("NATIVE_TRAINING_TOUCH PASS vertical finger swipe, no premature card selection, actual Eclipse entry")
	quit()
