extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func run()->void:
	# Validated UI fixture in the isolated test user-data directory; actual
	# completed-game record creation is tested separately.
	var record:=SiegeCustomRecords.new()
	assert(record.update("shared:4","win",3,40,49,0,0,1800))
	assert(record.update("wars:2","draw",3,20,29,0,0,0))
	# Existing honest six-wave legacy records without a saved clear time
	# remain compatible. A newly earned six-wave win saves the actual time.
	var legacy:=SiegeCustomRecords.empty_row("wars:economy:2")
	legacy.plays=1;legacy.wins=1;legacy.best_waves=6;legacy.best_lives=20;legacy.best_kills=71;legacy.last="win"
	var next:=record.records.duplicate(true);next["wars:economy:2"]=legacy
	assert(record.write_records(next))
	var invalid:=next.duplicate(true);invalid["wars:economy:2"].best_waves=7
	assert(not SiegeCustomRecords.valid({"schema":1,"records":invalid}))
	assert(record.update("wars:economy:4","win",6,40,139,0,0,4056))
	assert(record.update("wars:economy:4","win",6,40,140,0,0,4140))
	assert(record.get_record("wars:economy:4").fastest_full_win_ticks==4056)
	assert(record.update("maze","win",5,15,39,24,0,3200))
	assert(record.update("maze:heroic","win",8,12,78,26,0,5000))
	assert(record.update("hero:heroic:yuki","win",5,8,38,0,8,2400))
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var stable:String=scene.campaign.export_backup()
	assert(find_button(scene,"PERSONAL BESTS")==null)
	scene.home_modes.pressed.emit();await process_frame
	assert(find_button(scene,"CUSTOM GAMES").text.contains("11 MODES"))
	find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	for caption in ["SHARED SIEGE • OFFLINE","TOWER WARS","VANGUARD CLASH","MAZE TD","SWITCHBACK SIEGE","HERO DEFENSE","RUNE DRAFT","ABYSSAL CONVERGENCE","CROWNBREAKER SANCTUM","ELEMENTAL COVENANT","SHARED SIEGE • PRIVATE","PERSONAL BESTS"]:
		var card:=find_button(scene,caption);assert(card!=null and scene.get_viewport_rect().encloses(card.get_global_rect()),caption)
	assert(find_button(scene,"MAZE TD").text.contains("STORY 5/5") and find_button(scene,"MAZE TD").text.contains("HEROIC 8/8") and find_button(scene,"RUNE DRAFT").text.contains("PRIVATE DUEL") and find_button(scene,"ABYSSAL CONVERGENCE").text.contains("ENDLESS"))
	assert(find_button(scene,"RUNE DRAFT").text.contains("Fusion 0/8") and find_button(scene,"TOWER WARS").text.contains("EMBER EXCHANGE") and find_button(scene,"TOWER WARS").text.contains("4 played") and find_button(scene,"TOWER WARS").text.contains("Earned gold"))
	find_button(scene,"PERSONAL BESTS").pressed.emit();await process_frame;await process_frame
	var journal:SiegeCustomJournal=scene.custom_journal;assert(journal.row_labels.size()==7)
	assert(journal.row_labels.any(func(l):return l.text.contains("6/6 waves") and l.text.contains("71 KOs") and not l.text.contains("Fastest")))
	assert(journal.row_labels.any(func(l):return l.text.contains("6/6 waves") and l.text.contains("Fastest full win 135.2s")))
	assert(journal.row_labels.any(func(l):return l.text.contains("Maze 24 cells")) and journal.row_labels.any(func(l):return l.text.contains("Maze 26 cells") and l.text.contains("8/8 waves")) and journal.row_labels.any(func(l):return l.text.contains("Level 8")))
	journal.backup_button.pressed.emit();await process_frame
	var stored:String=journal.backup_text.text;assert(stored==record.export_backup())
	var data:Dictionary=JSON.parse_string(JSON.parse_string(stored).payload);data.records["shared:4"].plays+=1
	var payload:=JSON.stringify(data);var different:=JSON.stringify({"kind":SiegeCustomRecords.BACKUP_KIND,"payload":payload,"sha256":payload.sha256_text()})
	journal.backup_text.text=different;journal.restore_button.pressed.emit();await process_frame
	assert(is_instance_valid(journal.confirm) and journal.store.get_record("shared:4").plays==1)
	journal.confirm.hide();journal.confirm.canceled.emit();await process_frame
	assert(journal.store.get_record("shared:4").plays==1)
	journal.restore_button.pressed.emit();await process_frame;assert(is_instance_valid(journal.confirm))
	journal.confirm.hide();journal.confirm.confirmed.emit();await process_frame
	assert(journal.store.get_record("shared:4").plays==2)
	journal.backup_text.text="corrupt";journal.restore_button.pressed.emit();assert(journal.store.get_record("shared:4").plays==2)
	journal.request_back();await process_frame;assert(not journal.backup_open and journal.row_labels.size()==7)
	journal.request_back();await process_frame;assert(scene.custom_games_open)
	assert(scene.campaign.export_backup()==stable)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_CUSTOM_JOURNAL PASS all native custom cards fit, distinct earned record rows, export/confirm/cancel/invalid restore and campaign exact")
	quit()
