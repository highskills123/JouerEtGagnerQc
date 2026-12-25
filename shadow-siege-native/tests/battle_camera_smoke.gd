extends SceneTree
func _initialize()->void:call_deferred("run")
func touch(field:Control,pos:Vector2,pressed:bool)->void:
	var event:=InputEventScreenTouch.new()
	event.index=0;event.pressed=pressed;event.position=pos-field.position
	field._gui_input(event)
func drag(field:Control,pos:Vector2)->void:
	var event:=InputEventScreenDrag.new()
	event.index=0;event.position=pos-field.position
	field._gui_input(event)
func routed_touch(pos:Vector2,pressed:bool)->void:
	var event:=InputEventScreenTouch.new()
	event.index=1;event.pressed=pressed;event.position=pos
	root.push_input(event,true)
func routed_drag(pos:Vector2,delta:Vector2)->void:
	var event:=InputEventScreenDrag.new()
	event.index=1;event.position=pos;event.relative=delta
	root.push_input(event,true)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame;await process_frame
	var f=scene.field
	var original:Vector2=f.size
	assert(original==scene.field_view.size and scene.field_view.clip_contents and original.y>=580)
	var gold:int=scene.battle.gold
	var hero:Vector2=scene.battle.hero_cell
	scene.zoom_button.pressed.emit();await process_frame;await process_frame
	var zoomed:Vector2=scene.field_view.size
	assert(is_equal_approx(f.camera_zoom,1.35) and f.size.is_equal_approx(original*1.35))
	assert(zoomed.y>original.y+30 and scene.zoom_button.text=="ZOOM −")
	# Pan to both extremes and verify a drag doesn't deploy a guardian.
	var middle:=zoomed*0.5
	# Emulated mouse-down may precede the actual touch on Android; real
	# touch still takes ownership and releases normally.
	var mouse:=InputEventMouseButton.new()
	mouse.button_index=MOUSE_BUTTON_LEFT;mouse.pressed=true;mouse.position=middle-f.position
	f._gui_input(mouse)
	touch(f,middle,true);drag(f,middle-Vector2(300,300));touch(f,middle-Vector2(300,300),false)
	assert(f.position.is_equal_approx(zoomed-f.size))
	assert(scene.battle.gold==gold and scene.battle.towers.is_empty())
	touch(f,middle,true);drag(f,middle+Vector2(300,300));touch(f,middle+Vector2(300,300),false)
	assert(f.position==Vector2.ZERO and scene.battle.towers.is_empty())
	# Tap the actual transformed cell center, not an unzoomed screen coordinate.
	var pad:=Vector2i(1,1)
	var point:Vector2=f.center(Vector2(pad))+f.position
	touch(f,point,true)
	assert(scene.battle.towers.is_empty())
	touch(f,point,false)
	assert(scene.battle.towers.size()==1 and not scene.battle.tower_at(pad).is_empty())
	# Route an actual viewport touch through the clipped camera and confirm
	# Control-local coordinate conversion by the engine for a second pad.
	await process_frame
	var second:=Vector2i(2,1)
	var routed:Vector2=f.get_global_transform_with_canvas()*f.center(Vector2(second))
	routed_touch(routed,true);routed_touch(routed,false)
	assert(scene.battle.towers.size()==2 and not scene.battle.tower_at(second).is_empty())
	var drag_start:Vector2=scene.field_view.get_global_transform_with_canvas()*(zoomed*0.7)
	var drag_delta:=Vector2(-130,-100)
	var prior:Vector2=f.position
	routed_touch(drag_start,true);routed_drag(drag_start+drag_delta,drag_delta);routed_touch(drag_start+drag_delta,false)
	assert(f.position!=prior and scene.battle.towers.size()==2)
	var after:int=scene.battle.gold
	assert(after<gold)
	# Zoom can change while combat runs without changing gameplay or saved data.
	scene.launch.pressed.emit();assert(scene.battle.wave==1)
	scene.zoom_button.pressed.emit();await process_frame;await process_frame
	assert(f.size==original and f.position==Vector2.ZERO and f.camera_zoom==1.0)
	assert(scene.battle.gold==after and scene.battle.hero_cell==hero and scene.battle.towers.size()==2)
	assert(scene.battle.tower_at(pad).cell==pad)
	print("NATIVE_BATTLE_CAMERA PASS 35% larger native geometry, bounded drag, no accidental placement, exact transformed tap, unchanged live battle")
	quit()
