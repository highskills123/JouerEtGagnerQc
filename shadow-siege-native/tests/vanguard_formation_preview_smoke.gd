extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.variant_buttons[SiegeVanguardBoard.PORTRAIT_DUEL].pressed.emit();l.play_button.pressed.emit();l.set_process(false);await process_frame
	var a:=l.arena;var route:Array=a.geometry.routes[0];var cell:Array=route[8]
	l.roster_buttons.ranger.pressed.emit();a.cell_pressed.emit(Vector2i(int(cell[0]),int(cell[1])))
	var preview:=a.formation_preview
	assert(preview.kind=="ranger" and preview.range==2.25 and preview.low==5.75 and preview.high==10.25 and preview.points.size()>3)
	assert(preview.points[0]==a.route_position(route,5.75) and preview.points[-1]==a.route_position(route,10.25))
	var length:=0.0
	for i in range(preview.points.size()-1):
		var d:Vector2=preview.points[i+1]-preview.points[i];assert(absf(d.x)<.001 or absf(d.y)<.001);length+=d.length()
	assert(is_equal_approx(length,4.5) and l.current_frame().gold==600 and l.current_frame().vanguard.owned==0)
	l.roster_buttons.vanguard.pressed.emit();assert(is_equal_approx(a.formation_preview.range,.7) and a.formation_preview.kind=="vanguard")
	l.recruit_button.pressed.emit();assert(l.current_frame().gold==500 and l.current_frame().vanguard.owned==1)
	l.roster_buttons.ranger.pressed.emit();assert(a.formation_preview.kind=="vanguard" and is_equal_approx(a.formation_preview.range,.7))
	l.ready_button.pressed.emit()
	for i in range(200):
		l.advance(1.0/30.0)
		if l.current_frame().phase=="wave":break
	assert(l.current_frame().phase=="wave" and a.formation_preview.is_empty())
	l.queue_free();await process_frame
	print("NATIVE_VANGUARD_FORMATION_PREVIEW PASS actual route-distance initial reach, occupied role respected, no spending until true recruit, clears during combat")
	quit()
