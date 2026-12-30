extends SceneTree
func _initialize()->void:call_deferred("run")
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
	assert(b.gold==prior-int(b.data.towers[kind].cost));return true
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var old:=SiegeMazeBattle.new(data);var b:=SiegeMazeBattle.new(data,true)
	assert(not old.maze_heroic and old.map.waves==5 and old.maze_blocks.size()==4 and old.gold==900 and old.lives==15)
	assert(b.maze_heroic and b.map.waves==8 and b.map.waveQueues.size()==8 and b.maze_blocks.size()==8 and b.lives==12)
	for queue in b.map.waveQueues:
		for kind in queue:assert(data.enemies.has(kind))
	var start_path:=b.path.size()
	for i in range(6):assert(buy(b,"blade"))
	while buy(b,"spirit"):pass
	assert(b.path.size()>start_path)
	var seen:Dictionary={}
	for wave in range(1,9):
		assert(b.begin_wave())
		for i in range(20000):
			for e in b.enemies:
				seen[str(e.type)]=true
			if b.skill_cd<=0 and not b.enemies.is_empty():
				var e:Dictionary=b.enemies[0];b.cast(Vector2i(b.point(e).round()))
			b.step(1.0/30.0)
			if b.phase!="wave":break
		print("MAZE_HEROIC_REAL ",wave," ",b.phase," ",b.lives," ",b.kills," ",b.gold," route ",b.longest_route)
		if b.phase=="build":
			while buy(b,"spirit"):pass
		elif b.phase!="won":break
	assert(b.phase=="won" and b.wave==8 and b.lives>0 and b.longest_route>start_path and seen.has("archivist") and seen.has("tempest") and seen.has("sovereign"))
	var record:=SiegeCustomRecords.new("user://maze-heroic-proof.json")
	assert(record.record_solo(b) and not record.record_solo(b))
	assert(record.get_record("maze:heroic").wins==1 and record.get_record("maze:heroic").best_waves==8 and record.get_record("maze").plays==0)
	assert(record.get_record("maze:heroic").best_route==b.longest_route and record.get_record("maze:heroic").best_lives==12)
	assert(SiegeCustomRecords.new("user://maze-heroic-proof.json").get_record("maze:heroic")==record.get_record("maze:heroic"))
	assert(not record.update("maze:heroic","win",8,15,100,30,0,100))
	print("NATIVE_MAZE_HEROIC PASS real eight-wave legal victory with additional pillars, harder waves, paid route construction and actual boss pressure")
	quit()
