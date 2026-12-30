extends SceneTree
func _initialize()->void:call_deferred("run")
func shared(data:Dictionary,wars:bool)->void:
	var p:SiegeSharedPracticeClient=SiegeTowerWarsPracticeClient.new("user://unused-wars.json") if wars else SiegeSharedPracticeClient.new("user://unused-team.json")
	p.initialize_practice(data)
	assert(p.request_shared_queue(2))
	for cell in [Vector2i(1,5),Vector2i(2,5),Vector2i(2,4),Vector2i(3,7)]:assert(p.shared_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
	var game:=p.game;var sent:=false
	for i in range(SiegeSharedMatch.MAX_TICKS):
		if p.game==null:break
		if p.game.phase=="build" and p.shared_state.phase=="build":
			if wars and int(p.shared_state.wave)==1 and not sent:
				assert(p.shared_action("send",{"kind":"hound","gate":1}));sent=true
			if not game.ready.has(0):p.shared_action("ready")
		p.advance_local(1.0/30.0)
	assert(game.finished and p.record_saved and game.custom_recorded and not p.records.record_team(game))
	var r:=p.records.get_record("wars:2" if wars else "shared:2")
	assert(r.plays==1 and r.best_waves==int(game.result.team_scores[0][0]) and r.best_kills==int(game.result.team_scores[0][2]))
func maze(data:Dictionary,records:SiegeCustomRecords)->void:
	var b:=SiegeMazeBattle.new(data)
	# A legal long actual maze plus real enemy defense (not an injected
	# score). Record exact terminal outcome, even if the shrine falls.
	for y in range(7):
		if y!=2:assert(b.place(Vector2i(4,y),"blade"))
	for y in range(4,11):
		if y!=8:assert(b.place(Vector2i(11,y),"blade"))
	for i in range(5):
		if b.phase=="lost":break
		assert(b.begin_wave())
		for tick in range(6000):
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="build":
			for cell in [Vector2i(3,7),Vector2i(5,7),Vector2i(10,3),Vector2i(12,3)]:
				if b.gold>=125 and b.tower_at(cell).is_empty():b.place(cell,"spirit")
	assert(b.phase in ["won","lost"] and records.record_solo(b) and not records.record_solo(b))
	assert(records.get_record("maze").best_route>=24 and records.get_record("maze").plays==1)
func hero(data:Dictionary,records:SiegeCustomRecords)->void:
	var b:=SiegeHeroDefenseBattle.new(data,"akira",true)
	assert(b.equip("edge") and b.equip("focus"))
	for i in range(5):
		assert(b.begin_wave())
		for tick in range(6000):
			if b.hero_cd<=0 and not b.enemies.is_empty():
				var p:=Vector2i(b.point(b.enemies[0]).round())
				if b.path_cells.has(p):b.move_hero(p)
			if b.skill_cd<=0 and b.enemies.size()>=2:b.cast(Vector2i(b.point(b.enemies[0]).round()))
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="lost":break
		if b.phase=="build":
			for kind in SiegeHeroDefenseBattle.EQUIPMENT:b.equip(kind)
	assert(b.phase in ["won","lost"] and records.record_solo(b) and not records.record_solo(b))
	assert(records.get_record("hero:heroic:akira").best_level==b.hero_level and records.get_record("hero:story:akira").plays==0)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	shared(data,false);shared(data,true)
	var r:=SiegeCustomRecords.new();assert(r.get_record("shared:2").plays==1 and r.get_record("wars:2").plays==1 and r.get_record("shared:4").plays==0)
	maze(data,r);hero(data,r)
	var loaded:=SiegeCustomRecords.new();assert(loaded.records==r.records and loaded.records.size()==4)
	var backup:=r.export_backup()
	var fresh:=SiegeCustomRecords.new("user://custom-restored.json")
	assert(fresh.import_backup(backup).ok and fresh.records==r.records and fresh.import_backup(backup).reason=="unchanged")
	var envelope:Dictionary=JSON.parse_string(backup);envelope.payload+=" "
	assert(not fresh.import_backup(JSON.stringify(envelope)).ok and fresh.records==r.records)
	var different:Dictionary=JSON.parse_string(JSON.parse_string(backup).payload);different.records["shared:2"].plays+=1
	var payload:=JSON.stringify(different);var changed:=JSON.stringify({"kind":SiegeCustomRecords.BACKUP_KIND,"payload":payload,"sha256":payload.sha256_text()})
	assert(fresh.import_backup(changed).reason=="replace_confirmation" and fresh.records==r.records)
	assert(fresh.import_backup(changed,true).ok and fresh.get_record("shared:2").plays==2)
	var corrupt:="user://custom-corrupt.json";var f:=FileAccess.open(corrupt,FileAccess.WRITE);f.store_string("broken");f.close()
	var bad:=SiegeCustomRecords.new(corrupt);assert(not bad.warning.is_empty() and not bad.import_backup(backup,true).ok and FileAccess.get_file_as_string(corrupt)=="broken")
	print("NATIVE_CUSTOM_RECORDS PASS actual separate offline mode records, one-shot results, reload, safe checked backup and corrupt preservation")
	quit()
