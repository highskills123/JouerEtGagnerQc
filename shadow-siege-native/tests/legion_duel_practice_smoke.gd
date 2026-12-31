extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var p:=SiegeLegionPractice.new(data,"free",6,123,1);var m:=p.game
	assert(m.team_size==1 and p.frame().camps[1].members.size()==1)
	for pair in [[10,"bulwark"],[20,"ranger"],[30,"arcanist"],[40,"vanguard"]]:assert(p.human("recruit",{"slot":pair[0],"kind":pair[1]}))
	assert(p.human("worker") and p.human("ready"))
	var planned:=0;var paid:=false
	for tick in range(30000):
		if m.finished:break
		if m.phase=="build" and m.boards[0].wave>planned:
			planned=m.boards[0].wave;var b:=m.boards[0] as SiegeLegionBoard
			if m.embers[0]>=110:
				assert(p.human("send",{"kind":"armor","gate":0}));paid=true
			for pad in [45,55,60,65]:
				if b.seat_gold[0]>=100 and b.fighter_count(0)<8 and b.fighter_in_slot(0,pad).is_empty():assert(p.human("recruit",{"slot":pad,"kind":"vanguard"}))
			assert(p.human("ready"))
		p.advance(1.0/30.0)
	assert(m.finished and m.boards[0].wave==6 and m.boards[1].wave==6 and paid and p.record_saved)
	assert(p.records.get_record("legion:duel:free:6").plays==1 and p.records.get_record("legion:free:6").plays==0 and p.records.get_record("legion:duel:random:6").plays==0)
	assert(SiegeCustomRecords.max_waves("legion:duel:free:30")==30 and SiegeCustomRecords.max_lives("legion:duel:free:6")==520 and SiegeCustomRecords.max_lives("legion:free:6")==1200)
	var backup:=p.records.export_backup();var new_store:=SiegeCustomRecords.new("user://duel-restored.json")
	assert(new_store.import_backup(backup,true).ok and new_store.get_record("legion:duel:free:6").plays==1 and new_store.get_record("legion:free:6").plays==0)
	print("LEGION_DUEL_PRACTICE PASS human vs single real scripted rival, six actual waves and paid send, separate duel records and backup round-trip")
	quit()
