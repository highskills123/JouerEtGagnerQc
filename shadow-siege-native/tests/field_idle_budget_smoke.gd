extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var f=scene.field
	var b=scene.battle
	f.previous_visual_state=[]
	assert(f.visual_state_changed() and not f.visual_state_changed())
	assert(b.begin_wave() and f.visual_state_changed())
	assert(not f.visual_state_changed())
	b.step(.05)
	assert(f.visual_state_changed() and not f.visual_state_changed())
	b.add_fx(Vector2.ZERO,Vector2.ONE,Color.WHITE,"skill",0.3)
	assert(f.visual_state_changed() and not f.visual_state_changed())
	assert(b.place(Vector2i(1,1),"blade"))
	f.selected_cell=Vector2i(1,1)
	assert(f.selected_cell==Vector2i(1,1))
	print("NATIVE_FIELD_IDLE PASS stable frames skip repaint, live elapsed/effects/selection remain responsive")
	quit()
