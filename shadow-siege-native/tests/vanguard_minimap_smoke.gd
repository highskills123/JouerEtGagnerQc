extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.size_buttons[4].pressed.emit();l.play_button.pressed.emit();l.set_process(false);await process_frame;await process_frame
	var a:=l.arena;var map:=l.minimap;assert(not map.visible)
	l.roster_buttons.bulwark.pressed.emit();var cell:Array=a.geometry.routes[0][6];a.cell_pressed.emit(Vector2i(cell[0],cell[1]));l.recruit_button.pressed.emit()
	var before:=l.current_frame();assert(before.gold==445 and before.vanguard.owned==1)
	l.map_button.pressed.emit();await process_frame;assert(map.visible and l.map_button.text=="HIDE MAP")
	var marks:=map.marker_rows();var fighters:=marks.filter(func(row):return row.has("fighter_id"))
	assert(fighters.size()==1 and fighters[0].owner==0 and fighters[0].role=="bulwark")
	var gate:Array=a.geometry.routes[3][0];var e:=InputEventScreenTouch.new();e.index=0;e.position=map.map_point(Vector2(gate[0],gate[1]));e.pressed=true;map._gui_input(e);e.pressed=false;map._gui_input(e)
	assert(a.zoom_index==1 and l.current_frame().gold==before.gold and l.current_frame().vanguard.owned==before.vanguard.owned and l.selected_slot==6)
	assert(map.view_rect().size.x<map.map_rect().size.x or map.view_rect().size.y<map.map_rect().size.y)
	l.request_back();assert(not map.visible and a.zoom_index==0 and not is_instance_valid(l.leave_dialog) and l.practice!=null)
	l.ready_button.pressed.emit();l.map_button.pressed.emit();var moved:=false;var initial:Vector2=fighters[0].point
	for i in range(800):
		l.advance(1.0/30.0)
		var live:=map.marker_rows().filter(func(row):return row.has("fighter_id") and row.owner==0)
		if not live.is_empty() and live[0].point.distance_to(initial)>.1:moved=true;break
	assert(moved and l.current_frame().vanguard.owned==1)
	var gold:int=int(l.current_frame().gold);l.request_back();assert(a.zoom_index==0 and not map.visible and l.current_frame().gold==gold and not is_instance_valid(l.leave_dialog))
	l.queue_free();await process_frame
	print("NATIVE_VANGUARD_MINIMAP PASS real 4v4 moving own-team warrior, exact gate navigation, no gold or placement action, Back returns overview")
	quit()
