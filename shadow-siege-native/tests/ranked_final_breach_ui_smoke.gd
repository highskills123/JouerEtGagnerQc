extends SceneTree
var server:SiegeRankedServer
var lobby:SiegeRankedLobby
var rival:SiegeRankedClient
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();lobby.client.poll();rival.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1200)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Expected actual native final-breach state")
func tap(cell:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.pressed=true;e.position=lobby.arena.point(Vector2(cell));lobby.arena._gui_input(e)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	scene.show_ranked_lobby();await process_frame;await process_frame;lobby=scene.ranked_lobby
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://final-breach-ladder.json"));assert(server.start(0)==OK)
	lobby.server_port=server.port();rival=SiegeRankedClient.new("user://final-breach-rival.json")
	lobby.connect_button.pressed.emit();assert(rival.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and rival.connected)
	lobby.name_field.text="Breach Alpha";lobby.register_button.pressed.emit();assert(rival.register_player("Breach Rival"))
	await until(func():return lobby.client.authenticated and rival.authenticated)
	lobby.queue_button.pressed.emit();assert(rival.request_queue());await until(func():return lobby.in_match and not rival.match_id.is_empty(),true)
	assert(rival.action("ready"))
	lobby.move_button.pressed.emit();tap(Vector2i(4,0));await until(func():return not lobby.client.pending and int(lobby.client.state.hero.x)==4,true)
	lobby.roster.spirit.pressed.emit()
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		var count:int=lobby.client.state.towers.size()
		tap(cell);await until(func():return not lobby.client.pending and lobby.client.state.towers.size()==count+1,true)
	lobby.ready_button.pressed.emit()
	var observed:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+1000):
		await pump(true)
		if lobby.result_presentation_active:
			assert(lobby.client.final_snapshot_received and lobby.client.match_id.is_empty() and lobby.client.state.finished)
			assert(lobby.arena.final_visual_active and not lobby.arena.final_shrine_rows.is_empty() and lobby.ready_button.disabled)
			var row:Dictionary=lobby.arena.final_shrine_rows[0]
			assert(int(row.loss)==3 and lobby.arena.shrine_impact_info(row,69.0).text=="−3 SHRINE")
			assert(lobby.last_result.scores.own==[3,7,29] and lobby.last_result.outcome=="VICTORY")
			observed=true
			scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await process_frame
			break
		if not lobby.in_match:break
	assert(observed and not lobby.in_match and lobby.client.profile.rating==1016 and lobby.result_score_values.SHRINE.text.begins_with("7 – "))
	rival.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_FINAL_BREACH_UI PASS exact live five-archer Android plan, final-tick real three-life breach remains visible despite immediate server match completion; actual win +16, Back skip safe")
	quit()
