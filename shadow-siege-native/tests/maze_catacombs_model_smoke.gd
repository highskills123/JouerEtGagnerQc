extends SceneTree
func _initialize()->void:call_deferred("run")
func verify_route(b:SiegeMazeBattle)->void:
	assert(b.path[0]==Vector2(b.maze_gate) and b.path[-1]==Vector2(b.maze_shrine))
	var seen:Dictionary={}
	for i in range(b.path.size()):
		var cell:=Vector2i(b.path[i])
		assert(Rect2i(Vector2i.ZERO,b.board_extent()).has_point(cell) and not seen.has(cell) and b.tower_at(cell).is_empty() and not b.maze_blocks.has(cell))
		seen[cell]=true
		if i>0:assert(b.path[i-1].distance_to(b.path[i])==1)
func best(b:SiegeMazeBattle,kind:String)->Vector2i:
	var chosen:=Vector2i(-1,-1);var score:float=-1
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var cell:=Vector2i(x,y);var route:=b.candidate_route(cell)
			if route.is_empty():continue
			var n:=float(route.size()-b.path.size())*2.0
			for at in route:
				if Vector2(cell).distance_to(at)<=float(b.data.towers[kind].range):n+=1
			if n>score:score=n;chosen=cell
	return chosen
func buy(b:SiegeMazeBattle,kind:String)->bool:
	if b.gold<int(b.data.towers[kind].cost) or b.towers.size()>=b.guardian_capacity:return false
	var p:=best(b,kind);var prior:int=b.gold
	if p.x<0 or not b.place(p,kind):return false
	assert(b.gold==prior-int(b.data.towers[kind].cost));verify_route(b)
	return true
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var old:=SiegeMazeBattle.new(data);assert(old.board_extent()==Vector2i(16,11) and old.path.size()==16 and old.record_key()=="maze")
	var probe:=SiegeMazeBattle.new(data,false,true)
	for x in range(6,9):assert(probe.place(Vector2i(x,4),"blade"));verify_route(probe)
	var blocked_gold:=probe.gold;var blocked_path:=probe.path.duplicate();var revision:=probe.route_revision
	assert(not probe.place(Vector2i(9,4),"blade") and probe.gold==blocked_gold and probe.path==blocked_path and probe.route_revision==revision)
	assert(probe.sell(Vector2i(7,4)) and probe.place(Vector2i(9,4),"blade"));verify_route(probe)
	var records:=SiegeCustomRecords.new("user://catacombs-model-proof.json")
	for heroic in [false,true]:
		var b:=SiegeMazeBattle.new(data,heroic,true)
		assert(b.maze_catacombs and b.maze_heroic==heroic and b.board_extent()==Vector2i(10,18) and b.map.waves==8)
		assert(b.maze_blocks.size()==(21 if heroic else 17) and b.hero_cell==Vector2(b.maze_shrine));verify_route(b)
		var start_path:=b.path.size();assert(start_path>=30)
		var before:=b.gold;assert(not b.place(b.maze_gate,"blade") and not b.place(b.maze_shrine,"blade") and b.gold==before)
		for i in range(6):assert(buy(b,"blade"))
		while buy(b,"spirit"):pass
		assert(b.path.size()>start_path)
		var seen:Dictionary={}
		for wave in range(1,9):
			assert(b.begin_wave())
			for i in range(20000):
				for e in b.enemies:seen[str(e.type)]=true
				if b.skill_cd<=0 and not b.enemies.is_empty():b.cast(Vector2i(b.point(b.enemies[0]).round()))
				b.step(1.0/30)
				if b.phase!="wave":break
			print("CATACOMBS_REAL ",heroic," ",wave," ",b.phase," lives ",b.lives," gold ",b.gold," route ",b.longest_route)
			if b.phase=="build":
				while buy(b,"spirit"):pass
			elif b.phase!="won":break
		assert(b.phase=="won" and b.wave==8 and b.lives>0 and b.longest_route>start_path and seen.has("sovereign") and seen.has("tempest") and seen.has("archivist"))
		assert(records.record_solo(b) and not records.record_solo(b))
		assert(records.get_record(b.record_key()).best_waves==8 and records.get_record(b.record_key()).best_route==b.longest_route)
	assert(records.get_record("maze").plays==0 and records.get_record("maze:heroic").plays==0)
	var journal:=SiegeCustomJournal.new()
	assert(journal.caption("maze:catacombs:heroic")=="VERDANT CATACOMBS • HEROIC");journal.free()
	var restored:=SiegeCustomRecords.new("user://catacombs-restored.json")
	assert(restored.import_backup(records.export_backup()).ok and restored.get_record("maze:catacombs:heroic")==records.get_record("maze:catacombs:heroic"))
	print("NATIVE_MAZE_CATACOMBS_MODEL PASS real 10x18 winding portrait maze, legal paid construction, eight-wave wins and isolated records")
	quit()
