extends SceneTree
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var lobby:=SiegeVanguardLobby.new()
	lobby.setup(data);root.add_child(lobby);lobby.size=Vector2(720,1280);await settle()
	lobby.variant_buttons[SiegeVanguardBoard.PORTRAIT_DUEL].pressed.emit();lobby.play_button.pressed.emit();lobby.set_process(false);await settle()
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
		lobby.roster_buttons[pair[1]].pressed.emit()
		var c:Array=lobby.arena.geometry.routes[0][pair[0]];lobby.arena.cell_pressed.emit(Vector2i(int(c[0]),int(c[1])));lobby.recruit_button.pressed.emit()
	lobby.worker_button.pressed.emit();lobby.ready_button.pressed.emit()
	for i in range(10000):
		lobby.advance(1.0/30.0)
		if lobby.current_frame().phase=="build" and lobby.current_frame().wave==1:break
	lobby.show_raid_guide();await settle()
	var dialog:=lobby.raid_guide_dialog
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(dialog.visible and view.encloses(dialog.card.get_global_rect()) and view.encloses(dialog.get_ok_button().get_global_rect()))
	assert(dialog.body.text==dialog.dialog_text and dialog.body.text.contains("JADE SCARAB") and dialog.body.text.contains("never immediate gold."))
	assert(dialog.body.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART and dialog.scroll.horizontal_scroll_mode==ScrollContainer.SCROLL_MODE_DISABLED)
	assert(dialog.body.size.x<=dialog.scroll.size.x and dialog.scroll.get_h_scroll_bar().max_value<=dialog.scroll.get_h_scroll_bar().page+1)
	# Narrow preview of the same live guide: it must scroll vertically and
	# keep the close target accessible without changing the match.
	lobby.size=Vector2(480,800);await settle()
	var narrow_view:=Rect2(Vector2.ZERO,Vector2(480,800))
	assert(narrow_view.encloses(dialog.card.get_global_rect()) and narrow_view.encloses(dialog.get_ok_button().get_global_rect()))
	var bar:=dialog.scroll.get_v_scroll_bar()
	assert(bar.max_value>bar.page)
	dialog.scroll.scroll_vertical=roundi(bar.max_value-bar.page);await settle()
	assert(dialog.scroll.scroll_vertical>0 and is_equal_approx(float(dialog.scroll.scroll_vertical),bar.max_value-bar.page))
	assert(lobby.current_frame().vanguard.embers==110 and lobby.practice.game.send_receipts.is_empty())
	lobby.request_back();assert(not dialog.visible and lobby.current_frame().wave==1)
	lobby.size=Vector2(720,1280);await settle()
	lobby.show_raid_guide();await settle();assert(dialog.scroll.scroll_vertical==0)
	dialog.get_ok_button().pressed.emit();assert(not dialog.visible and lobby.practice!=null)
	# Native modal blocks background and preserves a custom second action.
	var panel:=SiegeVanguardInfoDialog.new();panel.title="VANGUARD • MATCH SUMMARY";panel.dialog_text="RESULT\n"+("Long wrapped text • 189 RP\n".repeat(42))
	lobby.add_child(panel);var received:Array[String]=[]
	var copy:=panel.add_button("COPY RESULT",true,"copy");panel.custom_action.connect(func(action_name):received.append(action_name))
	panel.popup_centered(Vector2i(640,670));await settle()
	assert(view.encloses(panel.get_ok_button().get_global_rect()) and view.encloses(copy.get_global_rect()))
	assert(panel.mouse_filter==Control.MOUSE_FILTER_STOP and panel.scroll.get_v_scroll_bar().max_value>panel.scroll.get_v_scroll_bar().page)
	copy.pressed.emit();assert(received==["copy"] and panel.visible)
	panel.get_ok_button().pressed.emit();assert(not panel.visible)
	lobby.queue_free();await settle()
	print("VANGUARD_INFO_DIALOG PASS actual seven-enemy live guide, 720x1280 and 480x800 no horizontal overflow, vertical scroll reaches bottom, fixed close, unchanged earned Ember, safe Back and independent copy action")
	quit()
