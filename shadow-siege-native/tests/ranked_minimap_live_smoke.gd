extends SceneTree
func _initialize()->void:call_deferred("run")
func count_kind(rows:Array[Dictionary],kind:String)->int:
	return rows.filter(func(row):return row.type==kind).size()
func verify_map(map:SiegeRankedMinimap,state:Dictionary)->void:
	var rows:=map.marker_rows()
	assert(count_kind(rows,"guardian")==state.towers.size())
	assert(count_kind(rows,"hostile")+count_kind(rows,"boss")==state.enemies.size())
	assert(count_kind(rows,"hero")==1)
	for i in range(state.towers.size()):
		var tower:Dictionary=state.towers[i]
		assert(rows[i].type=="guardian" and rows[i].point.is_equal_approx(map.map_point(Vector2(tower.x,tower.y))))
	var expected:Dictionary={}
	for i in range(state.enemies.size()):
		var e:Dictionary=state.enemies[i];var marker:=rows[state.towers.size()+i]
		assert(marker.type==("boss" if str(e.kind) in SiegeBattle.BOSS_TYPES else "hostile"))
		assert(marker.point.is_equal_approx(map.map_point(Vector2(e.x,e.y))))
		var route:Array=map.arena.routes[int(e.lane)]
		var close:=float(e.progress)>=float(route.size()-1)-2.0
		assert(marker.near_shrine==close)
		if close:
			var end:=Vector2(route[-1]);expected[end]=int(expected.get(end,0))+1
	assert(map.shrine_threats(rows)==expected and map.arena.shrine_approach_cells()==expected)
	var builds:=map.arena.shrine_approach_rebuilds
	var copied:=map.arena.shrine_approach_cells();copied[Vector2(-44,-44)]=99
	assert(map.arena.shrine_approach_cells()==expected and map.arena.shrine_approach_rebuilds==builds)
	for shrine in map.arena.shrine_health_rows():
		assert(int(shrine.incoming)==int(expected.get(Vector2(shrine.cell),0)))
	assert(rows[-1].point.is_equal_approx(map.map_point(Vector2(state.hero.x,state.hero.y))))
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var previous:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby;lobby.set_process(false)
	lobby.practice_four_button.pressed.emit();await process_frame
	lobby.practice_map_buttons[SiegeRankedDuel.RULESET].pressed.emit();await process_frame;await process_frame
	lobby.arena_zoom_button.pressed.emit();await process_frame
	var map:SiegeRankedMinimap=lobby.arena_camera.minimap
	assert(map.visible and map.marker_rows().size()==1)
	verify_map(map,lobby.battle_state())
	assert(lobby.battle_action("place",{"x":4,"y":2,"kind":"spirit"}))
	verify_map(map,lobby.battle_state());assert(count_kind(map.marker_rows(),"guardian")==1)
	lobby.ready_button.pressed.emit()
	var moved:=false;var last:Vector2=Vector2(-999,-999)
	for i in range(220):
		lobby.advance_team_practice(.25)
		var state:=lobby.battle_state()
		if not state.enemies.is_empty():
			verify_map(map,state)
			var point:Vector2=map.marker_rows()[1].point
			if last.x>-900 and not point.is_equal_approx(last):moved=true;break
			last=point
		if i%20==0:await process_frame
	assert(moved)
	# Genuine own defense can be lost while allied bots still have their
	# independent armies. Switching observer must replace marker rows,
	# not merge the old and new arrays or display rival positions.
	var alerted:=false;var measured:=false
	for i in range(2400):
		lobby.advance_team_practice(.25)
		if not lobby.battle_state().enemies.is_empty():
			verify_map(map,lobby.battle_state())
			if not map.shrine_threats(map.marker_rows()).is_empty():
				alerted=true
				if not measured:
					measured=true
					var expected:=map.arena.shrine_approach_cells()
					var rebuilds:=map.arena.shrine_approach_rebuilds
					var start:=Time.get_ticks_usec()
					for j in range(2000):
						var scanned:Dictionary={}
						for enemy in map.arena.state.enemies:
							if map.arena.enemy_near_shrine(enemy):
								var last_cell:=Vector2(map.arena.routes[int(enemy.lane)][-1]);scanned[last_cell]=int(scanned.get(last_cell,0))+1
						assert(scanned==expected)
					var scanned_us:=Time.get_ticks_usec()-start
					start=Time.get_ticks_usec()
					for j in range(2000):assert(map.arena.shrine_approach_cells()==expected)
					var cached_us:=Time.get_ticks_usec()-start
					assert(map.arena.shrine_approach_rebuilds==rebuilds)
					print("NATIVE_SHRINE_COUNT_MICROBENCH 2000 genuine frame reads ",scanned_us,"us scan / ",cached_us,"us cached")

		if lobby.team_practice.game.board_for(0).phase=="build":lobby.ready_button.pressed.emit()
		if not lobby.practice_active_allies().is_empty():break
		if i%40==0:await process_frame
	assert(alerted and measured and lobby.in_match and lobby.team_practice.game.board_for(0).phase=="lost")
	var own_gold:int=lobby.team_practice.game.board_for(0).gold
	lobby.team_aid_button.pressed.emit()
	var seat:=lobby.practice_spectator_seat
	assert(seat>0 and int(lobby.arena.state.seat)==seat and map.visible)
	verify_map(map,lobby.team_practice.game.state_for(seat))
	assert(count_kind(map.marker_rows(),"guardian")>1)
	# Tap map to navigate the watched field; never dispatch a game action.
	var before_seq:int=lobby.team_practice.game.next_sequence(seat)
	var tap:=InputEventScreenTouch.new();tap.pressed=true;tap.position=map.size-Vector2(10,10);map._gui_input(tap)
	assert(lobby.team_practice.game.next_sequence(seat)==before_seq and lobby.team_practice.game.board_for(0).gold==own_gold)
	for i in range(4):
		if lobby.practice_spectator_seat<0:break
		lobby.team_aid_button.pressed.emit()
	assert(lobby.practice_spectator_seat<0)
	verify_map(map,lobby.battle_state())
	assert(count_kind(map.marker_rows(),"guardian")==1)
	assert(scene.campaign.export_backup()==previous)
	lobby.request_leave()
	if is_instance_valid(lobby.leave_dialog):lobby.leave_dialog.confirmed.emit()
	await process_frame
	scene.queue_free();await process_frame
	print("NATIVE_LIVE_MINIMAP PASS true moving enemies, actual 125G guardian, hero position, genuine shrine approach warning, allowed ally snapshot switch with no stale markers, read-only camera and campaign unchanged")
	quit()
