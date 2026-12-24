extends SceneTree
func _initialize()->void:call_deferred("run")
func touch(scene:Control,pt:Vector2,pressed:bool)->void:
	var event:=InputEventScreenTouch.new();event.position=pt;event.pressed=pressed;event.index=0
	scene._input(event)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(14,true);await process_frame;await process_frame
	var rect:Rect2=scene.roster_scroll.get_global_rect()
	var start:Vector2=rect.position+Vector2(rect.size.x*0.8,rect.size.y*0.45)
	touch(scene,start,true)
	var drag:=InputEventScreenDrag.new();drag.index=0;drag.position=start-Vector2(330,0);drag.relative=Vector2(-330,0)
	scene._input(drag);touch(scene,drag.position,false)
	assert(scene.roster_scroll.scroll_horizontal>=300 and scene.battle.selected_type=="blade")
	var prior:int=scene.roster_scroll.scroll_horizontal
	scene.roster_next.pressed.emit()
	assert(scene.roster_scroll.scroll_horizontal>prior)
	scene.roster_previous.pressed.emit()
	assert(scene.roster_scroll.scroll_horizontal<=prior)
	scene.roster_scroll.scroll_horizontal=0
	await process_frame
	var point:Vector2=scene.roster_buttons.frost.get_global_rect().get_center()
	touch(scene,point,true);touch(scene,point,false)
	assert(scene.battle.selected_type=="frost")
	print("NATIVE_ROSTER_SWIPE PASS real touch events scroll horizontally without selecting; arrows and tap work")
	quit()
