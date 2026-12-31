extends SceneTree
class DiagnosticLobby extends SiegeLegionNetworkLobby:
	func diagnostic()->bool:return true
var server:SiegeLegionLabServer
var lobby:SiegeLegionNetworkLobby
var rival:SiegeLegionLabClient
func _initialize()->void:call_deferred("run")
func pump(ticks:int=0)->void:
	server.poll_network()
	if rival!=null:rival.poll()
	for i in range(ticks):server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,ticks:int=0,limit:int=1500)->void:
	for i in range(limit):
		await pump(ticks)
		if check.call():return
	assert(false,"missing actual ranked native state")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeLegionLabServer.new(data,SiegeRankedLadder.new("user://legion-rank-ui-host.json"));assert(server.enable_local_ranked() and server.start(0)==OK)
	lobby=DiagnosticLobby.new();lobby.setup_network(data,"free",6,server.port(),"user://legion-rank-ui-local.json",1);root.add_child(lobby);lobby.size=Vector2(720,1280)
	for i in range(5):await pump()
	assert(not lobby.ranking_row.visible)
	lobby.login_button.pressed.emit();await until(func():return lobby.client.connected)
	lobby.name_field.text="Rank UI Player";lobby.register_button.pressed.emit();await until(func():return lobby.client.ranked_enabled)
	assert(not lobby.auth_row.visible and lobby.network_heading.text.ends_with("PRIVATE") and lobby.round_row.visible and not lobby.ranked_rounds_label.visible)
	assert(lobby.ranking_row.visible and Rect2(Vector2.ZERO,lobby.size).encloses(lobby.ranked_button.get_global_rect()))
	lobby.ladder_button.pressed.emit();await until(func():return is_instance_valid(lobby.ranking_dialog) and lobby.ranking_dialog.visible)
	assert(lobby.ranking_dialog.dialog_text.contains("1000 RP") and lobby.ranking_dialog.dialog_text.contains("0 W / 0 L / 0 D • Streak 0"))
	assert(lobby.ranking_dialog.cancel_key(true) and lobby.ranking_dialog.visible)
	lobby.request_back();assert(not lobby.ranking_dialog.visible)
	assert(not lobby.ranking_dialog.cancel_key(true))
	lobby.ranked_button.pressed.emit()
	assert(lobby.ranked_choice and lobby.rounds==30 and not lobby.code_field.visible and not lobby.team_row.visible)
	assert(lobby.network_heading.text.ends_with("RANKED LOCAL") and lobby.ranked_rounds_label.visible and not lobby.round_row.visible and lobby.network_hint.text.contains("affects local RP"))
	lobby.ranked_button.pressed.emit();assert(lobby.round_row.visible and lobby.code_field.visible and lobby.network_heading.text.ends_with("PRIVATE"))
	lobby.ranked_button.pressed.emit();assert(lobby.ranked_choice and lobby.rounds==30)
	lobby.join_button.pressed.emit();await until(func():return lobby.client.queued.get("ranked",false))
	rival=SiegeLegionLabClient.new("user://legion-rank-ui-rival.json");assert(rival.connect_local(server.port())==OK)
	await until(func():return rival.connected);assert(rival.register_player("Rank UI Rival"));await until(func():return rival.authenticated);assert(rival.enable_legion());await until(func():return rival.ranked_enabled)
	assert(rival.queue_ranked_legion(1,"free"))
	await until(func():return lobby.active and not rival.legion_match_id.is_empty(),1)
	assert(lobby.ranked_mode() and lobby.rounds==30 and lobby.arena.extent==Vector2i(29,23) and not lobby.speed_button.is_visible_in_tree())
	lobby.select_pad(Vector2i(lobby.arena.world_pad(10)));lobby.role_buttons.vanguard.pressed.emit();lobby.build_button.pressed.emit()
	await until(func():return lobby.frame.own_fighters.size()==1,6)
	lobby.ready_button.pressed.emit();await until(func():return lobby.frame.ready,6)
	assert(rival.action_legion("ready"));await until(func():return lobby.frame.phase=="wave",6)
	rival.close()
	await until(func():return lobby.frame.finished,6)
	assert(lobby.client.ranked_receipt.recorded and int(lobby.client.ranked_receipt.delta)==16 and lobby.info.text.contains("+16 RP"))
	lobby.ready_button.pressed.emit();await process_frame
	assert(not lobby.active)
	lobby.ladder_button.pressed.emit();await until(func():return is_instance_valid(lobby.ranking_dialog) and lobby.ranking_dialog.visible)
	assert(lobby.ranking_dialog.dialog_text.contains("1016 RP") and lobby.ranking_dialog.dialog_text.contains("1 W / 0 L / 0 D • Streak 1"))
	lobby.queue_free();await process_frame
	lobby=DiagnosticLobby.new();lobby.setup_network(data,"random",30,server.port(),"user://legion-rank-ui-camps.json",4);root.add_child(lobby);lobby.size=Vector2(720,1280)
	await pump()
	lobby.login_button.pressed.emit();await until(func():return lobby.client.connected)
	lobby.name_field.text="Rank UI Camps";lobby.register_button.pressed.emit();await until(func():return lobby.client.ranked_enabled)
	lobby.ladder_button.pressed.emit();await until(func():return is_instance_valid(lobby.ranking_dialog) and lobby.ranking_dialog.visible)
	assert(lobby.ranking_dialog.dialog_text.contains("4v4 • RANDOM • FULL 30 WAVES") and lobby.ranking_dialog.dialog_text.contains("1000 RP") and lobby.ranking_dialog.dialog_text.contains("0 W / 0 L / 0 D • Streak 0"))
	lobby.queue_free();server.stop()
	print("LEGION_RANKED_NATIVE_UI PASS real local-ranked capability, Full30 matchmaking, two-account paid battle and genuine RP receipt/ladder")
	quit()
