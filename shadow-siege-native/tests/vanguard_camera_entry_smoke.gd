extends SceneTree
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func find_button(node:Node,prefix:String)->Button:
	if node is Button and node.text.begins_with(prefix):return node
	for child in node.get_children():
		var result:=find_button(child,prefix)
		if result!=null:return result
	return null
func touch(a:SiegeSharedArena,index:int,p:Vector2,down:bool)->void:
	var event:=InputEventScreenTouch.new();event.index=index;event.position=p;event.pressed=down;a._gui_input(event)
func drag(a:SiegeSharedArena,index:int,p:Vector2,delta:Vector2)->void:
	var event:=InputEventScreenDrag.new();event.index=index;event.position=p;event.relative=delta;a._gui_input(event)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await settle()
	scene.home_modes.pressed.emit();await settle()
	var direct:=find_button(scene,"LEGION CAMPS");var ranked:=find_button(scene,"RANKED PVP");var custom:=find_button(scene,"CUSTOM GAMES")
	var view:Rect2=scene.get_viewport_rect()
	assert(direct!=null and ranked!=null and custom!=null and view.encloses(direct.get_global_rect()) and view.encloses(ranked.get_global_rect()) and view.encloses(custom.get_global_rect()))
	assert(direct.text.contains("RANDOM 5 / FREE PICK") and ranked.text.contains("CLASSIC TD"))
	custom.pressed.emit();await settle();find_button(scene,"VANGUARD CLASH").pressed.emit();await settle()
	var l:SiegeVanguardLobby=scene.vanguard_lobby
	assert(is_instance_valid(l))
	l.size_buttons[4].pressed.emit();l.play_button.pressed.emit();l.set_process(false);await settle()
	var a:=l.arena;assert(a.extent==Vector2i(27,27) and a.zoom_index==0 and a.auto_zoom_on_drag)
	assert(view.encloses(l.full_map_button.get_global_rect()) and view.encloses(l.raids_button.get_global_rect()) and view.encloses(l.recruit_button.get_global_rect()))
	var before:=l.current_frame().duplicate(true)
	var normal_height:=a.size.y
	# Real viewport swipe directly from overview, no button prerequisite.
	var center:=a.board_rect.get_center();var delta:=Vector2(-70,40)
	touch(a,0,center,true);drag(a,0,center+delta,delta);touch(a,0,center+delta,false)
	assert(a.zoom_index==1 and l.current_frame()==before and l.selected_slot==-1)
	l.full_map_button.pressed.emit();await settle()
	assert(l.full_map_open and l.full_map_button.text=="CONTROLS" and a.size.y>normal_height+180 and not l.recruit_button.is_visible_in_tree() and view.encloses(l.full_map_button.get_global_rect()))
	var at:=a.size*.5;var focus_before:=a.focus
	touch(a,1,at,true);drag(a,1,at+Vector2(60,30),Vector2(60,30));touch(a,1,at+Vector2(60,30),false)
	assert(a.focus!=focus_before and l.current_frame()==before and l.selected_slot==-1)
	l.request_back();await settle()
	assert(not l.full_map_open and l.recruit_button.is_visible_in_tree() and l.raids_button.is_visible_in_tree() and is_equal_approx(a.size.y,normal_height) and l.current_frame()==before)
	l.request_back();assert(a.zoom_index==0 and l.current_frame()==before)
	# Gold worker and actual send flow on first clear, not a decorative button.
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:assert(l.practice.human("recruit",{"slot":pair[0],"kind":pair[1]}))
	assert(l.practice.human("worker"));l.refresh();assert(l.raids_button.text=="SEND ENEMIES")
	l.ready_button.pressed.emit()
	for i in range(10000):
		l.advance(1.0/30.0)
		if l.current_frame().wave==1 and l.current_frame().phase=="build":break
	assert(l.current_frame().vanguard.embers==110 and l.raids_button.text=="SEND ENEMIES ✓")
	l.raids_button.pressed.emit();await settle()
	assert(l.send_buttons.armor.visible and not l.send_buttons.armor.disabled and l.gate_button.visible)
	l.gate_button.pressed.emit();l.send_buttons.armor.pressed.emit()
	assert(l.practice.game.send_receipts[-1].gate==1 and l.current_frame().vanguard.embers==0)
	print("VANGUARD_CAMERA_ENTRY PASS real direct Legion entry vs classic, 729-cell overview swipe auto-zooms, expanded map and safe controls return, actual 4v4 worker→110 Ember→target gate raid")
	scene.queue_free();await settle();quit()
