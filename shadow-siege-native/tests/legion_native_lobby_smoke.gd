extends SceneTree
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func finger(a:SiegeSharedArena,i:int,at:Vector2,pressed:bool)->void:
	var event:=InputEventScreenTouch.new();event.index=i;event.position=at;event.pressed=pressed;a._gui_input(event)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeLegionLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await settle()
	assert(l.policy=="random" and l.rounds==30 and l.mode_buttons.size()==2 and l.length_buttons.size()==2)
	var view:=Rect2(Vector2.ZERO,l.size)
	assert(view.encloses(l.play_button.get_global_rect()) and l.mode_buttons.values().all(func(x):return view.encloses(x.get_global_rect())))
	l.length_buttons[6].pressed.emit();l.start(812);l.set_process(false);await settle()
	var a:=l.arena
	assert(a.extent==Vector2i(57,36) and a.camp_terrains.size()==2 and a.camp_actors.size()==2 and a.zoom_index==2)
	assert(a.camp_terrains[0].art.resource_path==SiegeLegionTerrain.CAMP_ART and a.camp_terrains[1].art.resource_path==SiegeLegionTerrain.CAMP_ART)
	assert(view.encloses(l.ready_button.get_global_rect()) and view.encloses(l.my_square.get_global_rect()) and l.role_buttons.size()==5 and not l.prev_role.visible and not l.next_role.visible)
	l.camps_view.pressed.emit();await settle()
	assert(a.zoom_index==0 and a.camp_terrains[0].board_rect.end.x<a.camp_terrains[1].board_rect.position.x)
	var target:=a.world_pad(10)
	assert(a.owned_pad_at(Vector2i(target))==10 and a.owned_pad_at(Vector2i(SiegeLegionGeometry.overview_cell(1,target)))==-1)
	l.my_square.pressed.emit();await settle()
	# Actual native tap in the player's own 13x13 construction square.
	var screen:=a.point(a.world_pad(10));assert(Rect2(Vector2.ZERO,a.size).has_point(screen))
	finger(a,0,screen,true);finger(a,0,screen,false)
	assert(l.selected_pad==10 and l.frame.gold==600 and not l.build_button.disabled)
	var amount:=int(SiegeVanguardBoard.role_spec(l.selected_role).cost)
	l.build_button.pressed.emit();assert(l.frame.gold==600-amount and l.frame.own_fighters.size()==1 and l.frame.own_fighters[0].pad==10)
	assert(a.builder_pending==10)
	l.worker_button.pressed.emit();assert(l.frame.workers==1)
	l.full_button.pressed.emit();await settle();assert(l.full_open and not l.panel.visible)
	l.request_back();await settle();assert(not l.full_open and l.panel.visible)
	l.ready_button.pressed.emit()
	for tick in range(25000):
		l.practice.advance(1.0/30.0)
		if l.practice.game.phase=="build" and l.practice.game.boards[0].wave==1:break
		if l.practice.game.finished:break
	l.refresh()
	assert(not l.frame.finished and l.frame.wave==1 and l.frame.choices.size()==5 and l.role_buttons.size()==5)
	assert(l.frame.camps[1].fighters.size()>0 and a.camp_actors[1].state.fighters.size()>0)
	l.queue_free();await settle()
	# Free pick is genuinely 12 choices reachable through the real page buttons.
	var free:=SiegeLegionLobby.new();free.setup(data);root.add_child(free);free.size=Vector2(720,1280);await settle()
	free.mode_buttons.free.pressed.emit();free.length_buttons[6].pressed.emit();free.start(812);free.set_process(false);await settle()
	assert(free.frame.choices.size()==12 and free.role_buttons.size()==5 and free.next_role.visible)
	free.next_role.pressed.emit();await settle();assert(free.role_page==1 and free.role_buttons.size()==5 and free.role_buttons.has(free.selected_role) and free.selection.text.begins_with("FIGHTERS 2/3"))
	free.next_role.pressed.emit();await settle();assert(free.role_page==2 and free.role_buttons.size()==2 and free.role_buttons.has("runelord") and free.role_buttons.has(free.selected_role) and free.selection.text.begins_with("FIGHTERS 3/3"))
	free.role_buttons.runelord.pressed.emit();free.select_pad(Vector2i(free.arena.world_pad(20)));free.build_button.pressed.emit()
	assert(free.frame.own_fighters[0].kind=="runelord" and free.frame.gold==400)
	free.queue_free();await settle()
	print("LEGION_NATIVE_UI PASS two displayed camps and eight owned squares, exact real Random5 choices, local camera/focus/full field, paid pad builder, actual AI wave then new choices; Free Pick 12 roles and real paid Runelord")
	quit()
