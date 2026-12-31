extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.variant_buttons[SiegeVanguardBoard.PORTRAIT_DUEL].pressed.emit();l.play_button.pressed.emit();l.set_process(false);await process_frame;await process_frame
	assert(not l.round_recap_label.visible)
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
		l.roster_buttons[pair[1]].pressed.emit();var raw:Array=l.arena.geometry.routes[0][pair[0]];l.arena.cell_pressed.emit(Vector2i(int(raw[0]),int(raw[1])));l.recruit_button.pressed.emit()
	l.worker_button.pressed.emit();l.ready_button.pressed.emit()
	for i in range(10000):
		l.advance(1.0/30.0)
		if l.practice.game.phase=="build" and l.current_frame().wave==1:break
	assert(l.round_recap_label.visible)
	var f:=l.current_frame();var r:Dictionary=f.round_recap
	assert(l.round_recap_label.text=="W1  +%d G (0 income)  +110 E  •  4 KOs  •  %d/4 alive"%[int(r.gold_earned),int(r.fighters_alive)])
	await process_frame;await process_frame
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(view.encloses(l.round_recap_label.get_global_rect()) and view.encloses(l.ready_button.get_global_rect()) and l.arena.board_rect.size.y/l.arena.size.y>.9)
	assert(view.encloses(l.raid_guide_button.get_global_rect()))
	l.raid_guide_button.pressed.emit();await process_frame
	assert(l.raid_guide_dialog.visible and l.raid_guide_dialog.dialog_text.contains("ONI • 110E") and l.raid_guide_dialog.dialog_text.contains("READY • 0 E left • 16G/clear after") and l.raid_guide_dialog.dialog_text.contains("SHAMAN • 185E"))
	assert(int(l.current_frame().vanguard.embers)==110 and l.practice.game.send_receipts.is_empty())
	l.request_back();assert(not l.raid_guide_dialog.visible and l.practice!=null)
	l.raids_button.pressed.emit();l.send_buttons.armor.pressed.emit();l.raids_button.pressed.emit();l.ready_button.pressed.emit()
	for i in range(10000):
		l.advance(1.0/30.0)
		if l.current_frame().phase=="wave":assert(not l.round_recap_label.visible)
		if l.practice.game.phase=="build" and l.current_frame().wave==2:break
	assert(l.round_recap_label.visible and l.round_recap_label.text.contains("(16 income)") and l.current_frame().round_recap.embers_earned==110)
	l.queue_free();await process_frame
	print("NATIVE_VANGUARD_ROUND_RECAP_LOBBY PASS actual paid raid and round reward display, exact income, hides during combat, portrait field and controls fit")
	quit()
