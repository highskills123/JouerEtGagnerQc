extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame;await process_frame
	var f=scene.field
	var b=scene.battle
	var whole:Rect2=f.combat_visible_region()
	assert(whole.size==f.size)
	var old_gold:int=b.gold
	scene.zoom_button.pressed.emit();await process_frame
	assert(f.camera_zoom==1.35)
	f.position=Vector2.ZERO
	var rect:Rect2=f.combat_visible_region()
	var unit:float=minf(f.size.x/10,f.size.y/8)*0.9
	assert(rect.size==f.camera_bounds())
	assert(f.unit_art_visible(rect.get_center(),unit))
	assert(f.unit_art_visible(Vector2(rect.end.x+unit*0.5,rect.get_center().y),unit))
	var out:=Vector2(rect.end.x+unit*1.6,rect.get_center().y)
	assert(not f.unit_art_visible(out,unit))
	assert(f.unit_art_visible(out,unit,true))
	assert(not f.unit_art_visible(Vector2(rect.end.x+unit*3,rect.get_center().y),unit,true))
	f.position=f.clamp_camera(f.camera_bounds()-f.size)
	assert(f.combat_visible_region().position==-f.position)
	assert(b.gold==old_gold and b.towers.is_empty())
	scene.zoom_button.pressed.emit()
	assert(f.unit_art_visible(Vector2(0,0),unit) and f.combat_visible_region().size==f.size)
	print("NATIVE_CAMERA_ART_CULL PASS actual clipped coordinates, overlapping silhouettes retained, larger boss margin, field state untouched")
	quit()
