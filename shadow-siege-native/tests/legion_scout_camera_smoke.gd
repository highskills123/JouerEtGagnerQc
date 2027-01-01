extends SceneTree
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeLegionLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await settle()
	l.mode_buttons.free.pressed.emit();l.start(812);l.set_process(false);await settle()
	assert(l.seat_buttons.size()==8 and l.seat_buttons[Vector2i(0,0)].text.begins_with("YOU"))
	var view:=Rect2(Vector2.ZERO,l.size);assert(l.seat_buttons.values().all(func(b):return view.encloses(b.get_global_rect())))
	l.select_pad(Vector2i(l.arena.world_pad(10)));assert(not l.build_button.disabled)
	var before:int=int(l.frame.gold);var selected:=l.arena.focus
	l.seat_buttons[Vector2i(1,3)].pressed.emit();await settle()
	assert(l.arena.zoom_index==2 and l.seat_focus==Vector2i(1,3) and l.arena.focus.x>40 and selected!=l.arena.focus)
	assert(l.selected_pad==-1 and l.build_button.disabled and l.frame.gold==before and l.frame.own_fighters.is_empty())
	l.seat_buttons[Vector2i(0,2)].pressed.emit();await settle();assert(l.arena.focus.y>15 and l.build_button.disabled)
	l.my_square.pressed.emit();await settle();assert(l.seat_focus==Vector2i(0,0) and l.arena.focus.x<13)
	l.select_pad(Vector2i(l.arena.world_pad(10)));l.role_buttons.vanguard.pressed.emit();l.build_button.pressed.emit()
	assert(l.frame.gold==500 and l.frame.own_fighters.size()==1)
	l.worker_button.pressed.emit();l.ready_button.pressed.emit()
	assert(l.seat_buttons[Vector2i(0,0)].text.contains("✓"))
	l.camps_view.pressed.emit();await settle();assert(l.arena.zoom_index==0 and l.seat_focus==Vector2i(-1,-1))
	l.queue_free();await settle()
	var duel:=SiegeLegionLobby.new();duel.setup(data);root.add_child(duel);duel.size=Vector2(720,1280);await settle()
	duel.size_buttons[1].pressed.emit();duel.start(812);duel.set_process(false);await settle()
	assert(duel.seat_buttons.size()==2)
	assert(duel.arena.camera_anchor==Vector2(6,6) and duel.arena.focus.distance_to(Vector2(6,6))<.1)
	# Reproduce the temporary wide/short layout that used to overwrite
	# the center (Android screenshot x=8.17 initially versus x=6 later).
	var original:=duel.arena.size
	duel.arena.size=Vector2(692,360);duel.arena.update_camera()
	assert(duel.arena.camera_anchor==Vector2(6,6) and duel.arena.focus.distance_to(Vector2(6,6))<.1)
	assert(is_equal_approx(duel.arena.tile,360.0/13.0))
	duel.arena.size=original;duel.arena.update_camera()
	assert(duel.arena.focus.distance_to(Vector2(6,6))<.1)
	# Free dragging releases the anchor and must not snap back on layout.
	var sector_tile:=duel.arena.tile
	duel.arena.pan_by(Vector2(-120,0));var freely_moved:=duel.arena.focus
	assert(duel.arena.camera_anchor.x<0 and freely_moved.x>6 and is_equal_approx(duel.arena.tile,sector_tile))
	duel.arena.update_camera();assert(duel.arena.focus.distance_to(freely_moved)<.1)
	duel.my_square.pressed.emit();await settle()
	assert(duel.arena.camera_anchor==Vector2(6,6) and duel.arena.focus.distance_to(Vector2(6,6))<.1)
	duel.seat_buttons[Vector2i(1,0)].pressed.emit();await settle()
	assert(duel.arena.focus.x>15 and duel.frame.gold==600 and duel.build_button.disabled)
	duel.king_status_buttons[1].pressed.emit();await settle()
	assert(duel.arena.camera_anchor==Vector2(22,21) and duel.arena.focus.y>9 and duel.message.begins_with("Viewing rival King"))
	duel.my_square.pressed.emit();await settle()
	assert(duel.arena.camera_anchor==Vector2(6,6) and duel.arena.focus.distance_to(Vector2(6,6))<.1 and duel.message.begins_with("Your construction square"))
	assert(duel.frame.gold==600 and duel.selected_pad==-1 and duel.build_button.disabled)
	# A true pinch-in from the fitted square enters the closer camera.
	var center:=duel.arena.size*.5;var fit_tile:=duel.arena.tile
	duel.arena.touch_press(0,center-Vector2(50,0));duel.arena.touch_press(1,center+Vector2(50,0))
	duel.arena.touch_drag(1,center+Vector2(100,0),Vector2(50,0))
	assert(not duel.arena.sector_fit and duel.arena.zoom_index==2 and duel.arena.tile>fit_tile and duel.arena.camera_anchor.x<0)
	duel.arena.touch_release(0,center-Vector2(50,0));duel.arena.touch_release(1,center+Vector2(100,0))
	duel.arena.zoom_about(1,duel.arena.size*.5,duel.arena.size*.5);assert(duel.arena.camera_anchor.x<0 and duel.arena.zoom_index==1)
	duel.my_square.pressed.emit();await settle()
	duel.zoom_button.pressed.emit();assert(duel.arena.camera_anchor.x<0 and duel.arena.zoom_index==0)
	duel.queue_free();await settle()
	print("LEGION_SCOUT_CAMERA PASS actual eight/two seat shortcuts, own and rival focus, ready state, no spend/foreign construction, true own paid build")
	quit()
