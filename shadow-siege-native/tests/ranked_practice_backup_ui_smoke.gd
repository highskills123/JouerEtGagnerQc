extends SceneTree
func _initialize()->void:call_deferred("run")
func play(lobby:SiegeRankedLobby,veteran:bool)->void:
	lobby.practice_two_button.pressed.emit();await process_frame;await process_frame
	if veteran:lobby.practice_level_button.pressed.emit()
	lobby.practice_map_buttons[SiegeRankedDuel.RULESET].pressed.emit();await process_frame;await process_frame
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		lobby.roster.spirit.pressed.emit()
		var touch:=InputEventScreenTouch.new();touch.pressed=true;touch.position=lobby.arena.point(Vector2(cell))
		lobby.arena._gui_input(touch);touch.pressed=false;lobby.arena._gui_input(touch);lobby.advance_team_practice(1.0/30.0)
	lobby.ready_button.pressed.emit()
	for i in range(1400):
		lobby.advance_team_practice(.25)
		if not lobby.in_match:break
		if lobby.team_practice.game.board_for(0).phase=="build":lobby.ready_button.pressed.emit()
		if i%30==0:await process_frame
	assert(lobby.team_practice_result_open and lobby.team_practice.recorded)
	lobby.request_leave();await process_frame;await process_frame
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var old:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby;lobby.set_process(false)
	await play(lobby,false)
	var first:String=lobby.practice_record.export_backup()
	await play(lobby,true)
	var second:String=lobby.practice_record.export_backup()
	assert(not first.is_empty() and first!=second and lobby.practice_record.records.size()==2)
	lobby.practice_two_button.pressed.emit();await process_frame;await process_frame
	lobby.practice_level_button.pressed.emit()
	assert(lobby.get_viewport_rect().encloses(lobby.practice_backup_button.get_global_rect()))
	lobby.practice_backup_button.pressed.emit();await process_frame;await process_frame
	assert(lobby.practice_backup_open and lobby.practice_backup_text.text==second and not lobby.practice_backup_copy.disabled)
	assert(lobby.get_viewport_rect().encloses(lobby.practice_backup_restore.get_global_rect()))
	lobby.practice_backup_text.text=first
	lobby.practice_backup_text.grab_focus();await process_frame
	scene.handle_native_back();await process_frame
	assert(lobby.practice_backup_open and not lobby.practice_backup_text.has_focus() and lobby.practice_backup_text.text==first)
	lobby.practice_backup_restore.pressed.emit();await process_frame
	assert(is_instance_valid(lobby.practice_restore_dialog) and lobby.practice_record.export_backup()==second)
	assert(lobby.get_viewport_rect().encloses(lobby.practice_restore_dialog.card.get_global_rect()))
	scene.handle_native_back();await process_frame
	assert(lobby.practice_restore_dialog==null and lobby.practice_backup_notice.text.contains("kept") and lobby.practice_record.export_backup()==second)
	lobby.practice_backup_restore.pressed.emit();await process_frame
	lobby.practice_restore_dialog.get_ok_button().pressed.emit();await process_frame
	assert(lobby.practice_restore_dialog==null and lobby.practice_backup_notice.text.contains("restored") and lobby.practice_record.export_backup()==first)
	assert(lobby.practice_record.records.size()==1)
	lobby.practice_backup_text.text="not a practice backup"
	lobby.practice_backup_restore.pressed.emit();await process_frame
	assert(lobby.practice_backup_notice.text.contains("Invalid") and lobby.practice_record.export_backup()==first)
	lobby.request_leave();await process_frame;await process_frame
	assert(lobby.practice_picker_open and not lobby.practice_backup_open and lobby.practice_bot_level=="veteran")
	assert(lobby.practice_record_labels[SiegeRankedDuel.RULESET].text.contains("UNPLAYED"))
	lobby.practice_level_button.pressed.emit();assert(lobby.practice_record_labels[SiegeRankedDuel.RULESET].text.contains("BEST"))
	assert(scene.campaign.export_backup()==old and lobby.client.identity.is_empty() and lobby.client.ws==null)
	scene.queue_free();await process_frame
	print("NATIVE_AI_BACKUP_UI PASS actual completed Standard/Veteran records, native Back and text preservation, confirmation cancel/replace, invalid backup refusal, isolated campaign and rank")
	quit()
