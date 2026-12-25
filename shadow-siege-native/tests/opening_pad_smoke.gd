extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	var pad:Vector2i=b.opening_recommended_pad()
	assert(pad.x>=0 and scene.field.opening_pad==pad and not b.path_cells.has(pad) and not b.blocked_cells.has(pad))
	var gold:int=b.gold
	assert(b.towers.is_empty())
	var reach:float=b.data.towers[b.selected_type].range*b.terrain_range_multiplier(pad)
	var count:int=0
	for road in b.path:
		if Vector2(pad).distance_to(road)<=reach:count+=1
	for x in range(10):
		for y in range(8):
			var candidate:=Vector2i(x,y)
			if b.path_cells.has(candidate) or b.blocked_cells.has(candidate):continue
			var n:int=0
			for road in b.path:
				if Vector2(candidate).distance_to(road)<=float(b.data.towers[b.selected_type].range)*b.terrain_range_multiplier(candidate):n+=1
			assert(count>=n)
	scene.move_button.pressed.emit()
	assert(scene.field.opening_pad.x<0)
	scene.move_button.pressed.emit()
	assert(scene.field.opening_pad==pad)
	scene._tile(pad)
	assert(not b.tower_at(pad).is_empty() and b.gold<gold and scene.field.opening_pad.x<0)
	scene.show_menu();scene.start(0,false,true);await process_frame
	assert(scene.field.opening_pad.x<0)
	print("NATIVE_OPENING_PAD PASS nonblocking real range recommendation, maximized coverage, mode cancellation, actual deployment and independent Survival")
	quit()
