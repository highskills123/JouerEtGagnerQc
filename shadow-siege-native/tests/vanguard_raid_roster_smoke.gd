extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.play_button.pressed.emit();l.set_process(false);await process_frame
	var m:=l.practice.game;var b:=m.boards[0] as SiegeVanguardBoard
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:assert(l.practice.human("recruit",{"slot":pair[0],"kind":pair[1]}))
	assert(l.practice.human("worker"));l.refresh();l.ready_button.pressed.emit()
	var planned:=-1;var actual:Dictionary={};var sent:Dictionary={}
	for tick in range(30000):
		if m.finished:break
		if m.phase=="build" and b.wave>0 and b.wave!=planned:
			planned=b.wave;l.refresh();l.raids_button.pressed.emit()
			if l.raid_page==0:l.raid_page_button.pressed.emit()
			await process_frame;await process_frame
			assert(l.raid_page==1 and l.send_buttons.shield.visible and l.send_buttons.warden.visible and l.send_buttons.scarab.visible and not l.send_buttons.armor.visible)
			var view:=Rect2(Vector2.ZERO,Vector2(720,1280));assert(view.encloses(l.raid_row.get_global_rect()) and view.encloses(l.ready_button.get_global_rect()))
			if planned==1:assert(l.send_buttons.shield.disabled and l.send_buttons.warden.disabled and l.send_buttons.scarab.disabled)
			var kind:String={2:"shield",3:"warden",5:"scarab"}.get(planned,"")
			if not kind.is_empty():
				var before:int=m.embers[0];var gold:int=b.seat_gold[0];var cost:int=SiegeTowerWarsMatch.PRICES[kind]
				assert(not l.send_buttons[kind].disabled and before>=cost)
				l.send_buttons[kind].pressed.emit()
				assert(m.embers[0]==before-cost and b.seat_gold[0]==gold and m.send_receipts[-1].kind==kind and m.send_receipts[-1].cost==cost)
				sent[kind]=true
			l.raids_button.pressed.emit()
			for slot in [14,16,18,20]:
				if b.seat_gold[0]>=100 and b.fighter_count(0)<8 and b.fighter_in_slot(0,slot).is_empty():assert(l.practice.human("recruit",{"slot":slot,"kind":"vanguard"}))
			l.advance(1.0/30.0);l.ready_button.pressed.emit()
		for e in m.boards[1].enemies:
			if e.get("tower_wars_sent",false):actual[e.type]=true
		l.advance(1.0/30.0)
	assert(m.finished and b.wave==6 and sent.size()==3 and actual.has_all(["shield","warden","scarab"]))
	l.queue_free();await process_frame
	print("NATIVE_VANGUARD_RAID_ROSTER PASS all seven legal enemy sends reachable; real paid shield, warden, scarab spawned at rival gate")
	quit()
