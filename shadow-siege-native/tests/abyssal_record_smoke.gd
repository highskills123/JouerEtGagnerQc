extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var path:="user://abyss-record-test.json"
	var store:=SiegeCustomRecords.new(path)
	assert(store.update("maze","win",5,15,39,24,0,1800))
	var before:=store.get_record("maze")
	var b:=SiegeAbyssalBattle.new(data,"yuki")
	assert(not store.record_abyssal(b) and b.begin_wave())
	assert(not store.record_abyssal(b))
	for i in range(12000):
		b.step(1.0/30.0)
		if b.phase!="wave":break
	assert(b.phase=="build" and b.cleared==1 and b.last_clear_lives<b.max_lives)
	assert(store.record_abyssal(b))
	var row:=store.get_record("abyss:story")
	assert(row.plays==1 and row.best_waves==1 and row.best_lives==b.last_clear_lives and row.best_kills==b.last_clear_kills and row.last=="active" and row.wins==0)
	assert(store.record_abyssal(b) and store.get_record("abyss:story").plays==1)
	var reopened:=SiegeCustomRecords.new(path);assert(reopened.get_record("abyss:story")==row)
	assert(store.record_abyssal(b,true) and not store.record_abyssal(b,true))
	assert(store.get_record("abyss:story").last=="retired" and store.get_record("abyss:story").plays==1)
	var hard:=SiegeAbyssalBattle.new(data,"akira",true)
	for w in range(1,5):
		assert(hard.begin_wave())
		for i in range(12000):
			hard.step(1.0/30.0)
			if hard.phase!="wave":break
		assert(store.record_abyssal(hard))
		if hard.phase=="lost":break
	assert(hard.phase=="lost" and not store.record_abyssal(hard))
	var h:=store.get_record("abyss:heroic")
	assert(h.plays==1 and h.best_waves==hard.cleared and h.last=="loss" and h.wins==0)
	assert(store.get_record("maze")==before and not store.update("abyss:story","win",100,18,100,0,0,0))
	var backup:=store.export_backup();var restored:=SiegeCustomRecords.new("user://abyss-record-restore.json")
	assert(restored.import_backup(backup).ok and restored.records==store.records)
	var envelope:Dictionary=JSON.parse_string(backup);var body:Dictionary=JSON.parse_string(envelope.payload)
	body.records["abyss:story"].wins=1
	envelope.payload=JSON.stringify(body);envelope.sha256=envelope.payload.sha256_text()
	assert(not restored.import_backup(JSON.stringify(envelope),true).ok and restored.records==store.records)
	var journal:=SiegeCustomJournal.new();journal.setup(data,path);root.add_child(journal);await process_frame
	assert(journal.row_labels.size()==3 and journal.row_labels.any(func(l):return l.text.contains("Endless personal best")) and journal.caption("abyss:heroic").contains("HEROIC"))
	journal.queue_free();await process_frame
	print("NATIVE_ABYSSAL_RECORD PASS actual per-cleared-wave persistent best, one run count, explicit retire/actual defeat, distinct difficulty, checksum restore and forged win rejection")
	quit()
