extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [1,2,4]:
		var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
		l.size_buttons[size].pressed.emit();l.play_button.pressed.emit();l.set_process(false)
		await process_frame;await process_frame
		assert(l.squad_button.visible==(size>1))
		if size==1:assert(l.squad_text().is_empty());l.queue_free();await process_frame;continue
		var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
		assert(view.encloses(l.squad_button.get_global_rect()) and view.encloses(l.ready_button.get_global_rect()) and view.encloses(l.arena.get_global_rect()))
		var f:=l.current_frame()
		var before:=SiegeVanguardSquadGuide.rows(f)
		assert(before.size()==size and before.all(func(r):return r.total==0))
		l.squad_button.pressed.emit();await process_frame;await process_frame
		assert(l.squad_dialog.visible and view.encloses(l.squad_dialog.get_ok_button().get_global_rect()) and l.squad_dialog.dialog_text.contains("GATE %d"%size))
		assert(l.squad_dialog.dialog_text.contains("YOU • PREPARING") and l.squad_dialog.dialog_text.contains("Only your team's accepted formation"))
		assert(l.squad_gate_buttons.size()==size and l.squad_gate_buttons.all(func(b):return view.encloses(b.get_global_rect())))
		assert(l.squad_dialog.squad_cards.size()==size and not l.squad_dialog.body.visible)
		assert(l.squad_dialog.squad_summary.text.contains("SHARED SHRINE  %d/%d"%[10*size,10*size]))
		for i in range(size):
			assert(l.squad_dialog.scroll.get_global_rect().encloses(l.squad_dialog.squad_cards[i].get_global_rect()))
			assert(l.squad_dialog.squad_card_texts[i].text.contains("WARRIORS 0/0") and l.squad_dialog.squad_card_texts[i].text.contains("FOES 0"))
		assert(l.squad_dialog.squad_state_texts[0].text=="PREPARING")
		# At smaller phone viewport the scrolling container keeps buttons usable.
		l.size=Vector2(480,800);await process_frame;await process_frame
		var narrow:=Rect2(Vector2.ZERO,Vector2(480,800))
		assert(narrow.encloses(l.squad_dialog.card.get_global_rect()) and l.squad_gate_buttons.all(func(b):return narrow.encloses(b.get_global_rect())))
		assert(l.squad_dialog.squad_body.size.x<=l.squad_dialog.scroll.size.x)
		l.size=Vector2(720,1280);await process_frame;await process_frame

		var selected_before:=l.selected_slot
		l.squad_gate_buttons[size-1].pressed.emit();await process_frame
		assert(not l.squad_dialog.visible and l.arena.zoom_index==1 and l.selected_slot==selected_before)
		var gate:Array=l.arena.geometry.routes[size-1][0]
		assert(l.arena.visible_cell(Vector2i(int(gate[0]),int(gate[1]))))
		assert(l.current_frame().gold==600 and l.current_frame().vanguard.embers==0 and l.current_frame().vanguard.owned==0)
		l.request_back();assert(l.arena.zoom_index==0 and l.practice!=null)
		l.squad_button.pressed.emit();await process_frame;l.request_back()
		assert(not l.squad_dialog.visible and l.current_frame().gold==600)
		l.queue_free();await process_frame
	print("VANGUARD_SQUAD PASS true native 2v2 and 4v4 overview, no solo clutter, accepted own-side gate rows, map and controls fit, Back and resource neutrality")
	quit()
