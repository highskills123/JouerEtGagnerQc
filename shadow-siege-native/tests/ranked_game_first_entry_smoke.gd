extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	scene.show_mode_menu();await process_frame;await process_frame
	var entry:Button=null
	for child in scene.root_box.get_children():
		if child is Button and child.text.contains("RANKED PVP"):entry=child
	assert(entry!=null and entry.text.contains("1v1 / 2v2 / 4v4") and entry.text.contains("OFFLINE"))
	assert(entry.icon.resource_path.ends_with("pvp-team-banner.webp") and entry.get_index()<scene.home_survival.get_index())
	assert(scene.get_viewport_rect().encloses(entry.get_global_rect()))
	entry.pressed.emit();await process_frame;await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby;lobby.set_process(false)
	assert(lobby.lobby_art.texture.resource_path.ends_with("pvp-team-banner.webp"))
	assert(lobby.practice_row.get_index()<lobby.network_notice.get_index() and lobby.practice_row.get_child(0)==lobby.practice_two_button and lobby.practice_row.get_child(1)==lobby.practice_four_button)
	for b in [lobby.practice_two_button,lobby.practice_four_button,lobby.connect_button,lobby.practice_button,lobby.clockwork_practice_button]:
		assert(b.is_visible_in_tree() and lobby.get_viewport_rect().encloses(b.get_global_rect()))
	assert(not lobby.practice_two_button.disabled and not lobby.practice_four_button.disabled)
	# A real server connection must not shift the account inputs from under a finger.
	var server:=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://first-entry-login.json"))
	assert(server.start(0)==OK);lobby.server_port=server.port()
	var before:=lobby.name_field.get_global_rect()
	lobby.name_field.text="Local Test Player"
	lobby.connect_button.pressed.emit()
	for i in range(120):
		server.poll_network();lobby.client.poll();await process_frame
		if lobby.client.connected:break
	assert(lobby.client.connected and not lobby.register_button.disabled)
	await process_frame;await process_frame
	assert(lobby.name_field.get_global_rect()==before and lobby.practice_row.get_index()<lobby.network_notice.get_index())
	assert(lobby.name_field.text=="Local Test Player")
	lobby.client.close();server.stop();lobby.client=SiegeRankedClient.new("user://first-entry-unused.json")
	lobby.refresh_lobby();await process_frame;await process_frame

	lobby.practice_four_button.pressed.emit();await process_frame;await process_frame
	assert(lobby.practice_picker_open and lobby.practice_picker_size==4 and lobby.practice_map_buttons.size()==4)
	lobby.practice_map_buttons[SiegeRankedDuel.CLOCKWORK_RULESET].pressed.emit();await process_frame
	assert(lobby.in_match and lobby.team_practice.game.team_size==4 and lobby.battle_state().ruleset==SiegeRankedDuel.CLOCKWORK_RULESET)
	lobby.request_leave();lobby.leave_dialog.confirmed.emit();await process_frame
	assert(lobby.client.identity.is_empty() and lobby.client.ws==null)
	scene.queue_free();await process_frame
	print("NATIVE_GAME_FIRST_PVP PASS prominent accurate complete arena card, artwork, offline buttons before account setup and actual four-player-per-team practice entry")
	quit()
