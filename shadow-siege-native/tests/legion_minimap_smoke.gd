extends SceneTree
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func tap(c:Control,local:Vector2,down:bool)->void:
	var p:=c.get_global_transform()*local
	var e:=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.global_position=p;e.pressed=down
	e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
	root.push_input(e,true)
func play(data:Dictionary,players:int)->void:
	var l:=SiegeLegionLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await settle()
	l.players=players;l.policy="free";l.rounds=6;l.start(812);l.set_process(false);await settle()
	var a:=l.arena;var m:=l.minimap;var view:=Rect2(Vector2.ZERO,l.size)
	assert(m.is_visible_in_tree() and view.encloses(m.get_global_rect()) and not m.get_global_rect().intersects(a.get_global_rect()))
	assert(view.encloses(l.ready_button.get_global_rect()) and view.encloses(l.my_square.get_global_rect()) and a.size.y>=360)
	assert(m.routes_cache.size()==players*2 and m.map_rect().size.x>100 and m.map_rect().size.y>65)
	for side in range(2):
		for lane in range(players):
			var world:=a.overview_cell(side,Vector2(SiegeLegionGeometry.sector(lane).get_center()))
			assert(m.world_at(m.map_point(world)).distance_to(world)<.001)
			assert(m.map_rect().grow(.01).encloses(m.seat_rect(side,lane)))
	var initial:=m.view_rect();assert(initial.size.x>0 and initial.size.x<m.map_rect().size.x and m.map_rect().grow(.01).encloses(initial))
	var initial_gold:int=l.frame.gold;var initial_seq:int=l.frame.next_seq
	l.select_pad(Vector2i(a.world_pad(10)));assert(not l.build_button.disabled)
	var foe:=a.overview_cell(1,Vector2(6,6))
	tap(m,m.map_point(foe),true);tap(m,m.map_point(foe),false);await settle()
	assert(a.focus.x>float(a.extent.x)*.5 and a.camera_anchor.x<0 and l.selected_pad==-1 and l.build_button.disabled)
	assert(l.frame.gold==initial_gold and l.frame.next_seq==initial_seq and l.frame.own_fighters.is_empty())
	assert(m.view_rect().get_center().x>initial.get_center().x)
	# Real touch drag remains inside the dedicated mini-map and moves
	# the camera continuously without accidentally emitting pad input.
	var start:=m.map_point(foe);var end:=m.map_point(Vector2(6,6))
	var down:=InputEventScreenTouch.new();down.index=0;down.pressed=true;down.position=start;m._gui_input(down)
	var drag:=InputEventScreenDrag.new();drag.index=0;drag.position=end;drag.relative=end-start;m._gui_input(drag)
	down.pressed=false;down.position=end;m._gui_input(down);await settle()
	assert(a.focus.x<float(a.extent.x)*.5 and l.frame.next_seq==initial_seq and l.selected_pad==-1)
	l.camps_view.pressed.emit();await settle();assert(a.zoom_index==0 and m.view_rect().size.distance_to(m.map_rect().size)<.01)
	tap(m,m.map_point(foe),true);tap(m,m.map_point(foe),false);await settle();assert(a.zoom_index==2 and a.focus.x>float(a.extent.x)*.5)
	l.full_button.pressed.emit();await settle();assert(l.full_open and m.is_visible_in_tree() and not m.get_global_rect().intersects(a.get_global_rect()))
	l.request_back();await settle();assert(not l.full_open and m.is_visible_in_tree())
	l.my_square.pressed.emit();await settle();assert(a.camera_anchor==Vector2(6,6))
	l.select_pad(Vector2i(a.world_pad(10)));l.role_buttons.vanguard.pressed.emit();l.build_button.pressed.emit()
	assert(l.frame.own_fighters.size()==1 and l.frame.gold==500)
	var prep_rows:=m.marker_rows()
	assert(prep_rows.filter(func(r):return r.kind=="king").size()==2 and prep_rows.any(func(r):return r.kind=="fighter" and r.side==0))
	l.ready_button.pressed.emit()
	for tick in range(10000):
		l.practice.advance(1.0/30.0)
		if l.practice.game.phase=="wave" and not l.practice.game.boards[0].enemies.is_empty():break
	l.refresh()
	assert(l.frame.phase=="wave")
	var markers:=m.marker_rows()
	for side in range(2):
		var camp:Dictionary=l.frame.camps[side]
		var alive:Array=camp.enemies.filter(func(e):return float(e.hp)>0)
		var rows:=markers.filter(func(r):return r.side==side and r.kind=="enemy")
		assert(rows.size()==alive.size())
		for row in rows:
			var actor:Dictionary=alive.filter(func(e):return int(e.id)==row.id)[0]
			var world:=a.overview_cell(side,Vector2(actor.at[0],actor.at[1]))
			assert(row.point.distance_to(m.map_point(world))<.01)
	assert(markers.any(func(r):return r.kind=="enemy") and markers.all(func(r):return not r.has("gold") and not r.has("workers") and not r.has("choices")))
	l.queue_free();await settle()
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	await play(data,4);await play(data,1)
	print("LEGION_MINIMAP PASS actual 1v1/4v4 public sectors, live mirrored fighter/enemy/King positions, real touch tap and drag, camera rectangle/full map, zero spending or pad selection, genuine paid combat")
	quit()
