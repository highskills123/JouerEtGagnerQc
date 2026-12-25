extends SceneTree
func _initialize()->void:call_deferred("run")
func touch(f:Control,p:Vector2,pressed:bool,index:int=0)->void:
	var event:=InputEventScreenTouch.new()
	event.index=index;event.pressed=pressed;event.position=p
	f._gui_input(event)
func drag(f:Control,p:Vector2)->void:
	var event:=InputEventScreenDrag.new()
	event.index=0;event.position=p
	f._gui_input(event)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle;var f=scene.field
	scene.set_process(false)
	scene.launch.pressed.emit();b.queue.clear();b.spawn("scout");b.spawn("scout")
	b.enemies[0].progress=1.3;b.enemies[1].progress=2.0
	scene.skill_button.pressed.emit()
	var counts:Dictionary=b.skill_target_counts()
	var best:Vector2i
	for c in counts:
		if counts[c]==2:best=c;break
	var pos:Vector2=f.center(Vector2(best))
	touch(f,pos,true)
	assert(f.skill_preview_cell==best and f.skill_preview_count()==2 and b.skill_cd==0.0)
	drag(f,pos+Vector2(30,0))
	assert(f.skill_preview_cell.x<0)
	touch(f,pos+Vector2(30,0),false)
	assert(b.skill_cd==0.0 and scene.mode=="skill")
	touch(f,pos,true);assert(f.skill_preview_count()==2)
	touch(f,pos,false)
	assert(b.skill_cd>0.0 and f.skill_preview_cell.x<0 and scene.mode=="build")
	print("NATIVE_SKILL_PREVIEW_TOUCH PASS exact real targets on press, drag cancels, tap release casts once without moving or spending early")
	quit()
