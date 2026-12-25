extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame;await process_frame
	var original:Vector2=scene.field_view.size
	var before_gold:int=scene.battle.gold
	var before:Dictionary={}
	for kind in scene.roster_buttons:before[kind]=scene.roster_buttons[kind].text
	scene.zoom_button.pressed.emit();await process_frame;await process_frame;await process_frame
	var f=scene.field
	var compact:Vector2=scene.field_view.size
	assert(compact.y>original.y+30 and f.size.is_equal_approx(original*1.35))
	assert(scene.move_button.size.y>=72 and scene.skill_button.size.y>=72 and scene.launch.size.y>=72)
	assert(scene.roster_buttons.size()==33 and scene.roster_scroll.size.y>=90)
	for kind in scene.roster_buttons:
		var c:Button=scene.roster_buttons[kind]
		var price:String=before[kind].split("\n")[-1]
		assert(c.text.contains(price) and c.text.contains(str(scene.catalog.roles.get(kind,"damage")).to_upper()))
		assert(c.size.y<=scene.roster_scroll.size.y+1)
	var pad:=Vector2i(1,1)
	f.position=Vector2.ZERO
	scene._tile(pad)
	assert(not scene.battle.tower_at(pad).is_empty() and scene.battle.gold<before_gold)
	assert(scene.sell_button.visible and scene.upgrade_button.visible and scene.priority_button.visible)
	scene.zoom_button.pressed.emit();await process_frame;await process_frame;await process_frame
	assert(f.camera_zoom==1.0 and f.size==scene.field_view.size and f.position==Vector2.ZERO)
	for kind in scene.roster_buttons:assert(scene.roster_buttons[kind].text==before[kind])
	assert(scene.battle.towers.size()==1)
	print("NATIVE_COMPACT_ZOOM PASS field viewport ",original," -> ",compact,", 33 roster choices, controls and actual deployment retained")
	quit()
