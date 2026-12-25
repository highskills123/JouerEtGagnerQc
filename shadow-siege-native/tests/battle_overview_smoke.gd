extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame;await process_frame
	var f=scene.field
	var m=scene.battle_overview
	assert(not m.visible)
	var gold:int=scene.battle.gold
	scene.zoom_button.pressed.emit();await process_frame
	assert(m.visible and m.size.x>=140 and m.size.y>=110)
	var view:Rect2=m.camera_window()
	assert(view.size.is_equal_approx(m.map_size()*f.camera_bounds()/f.size))
	m.recenter_at(m.MARGIN)
	assert(f.position==Vector2.ZERO)
	m.recenter_at(m.size-m.MARGIN)
	assert(f.position.is_equal_approx(f.camera_bounds()-f.size))
	# The Godot viewport routes a real tap to the inset instead of the field below.
	var target:Vector2=m.get_global_transform_with_canvas()*m.MARGIN
	var e:=InputEventScreenTouch.new()
	e.index=0;e.position=target;e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
	assert(f.position==Vector2.ZERO and scene.battle.gold==gold and scene.battle.towers.is_empty())
	assert(m.camera_window().position.is_equal_approx(m.MARGIN))
	scene.launch.pressed.emit()
	assert(scene.battle.wave==1)
	scene.battle.spawn("boss")
	scene.battle.step(0.05)
	m.queue_redraw();await process_frame;await process_frame
	assert(m.visible and scene.battle.enemies.size()>0)
	scene.zoom_button.pressed.emit()
	assert(not m.visible and f.camera_zoom==1.0 and f.position==Vector2.ZERO)
	print("NATIVE_BATTLE_OVERVIEW PASS live tactical map, bounded camera rectangle, routed touch cannot deploy through overlay, original view restored")
	quit()
