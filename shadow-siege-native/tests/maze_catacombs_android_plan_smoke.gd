extends SceneTree
## Exact installed-touch candidate: no award/score injection and no spell
## assistance; uses the same legal source heuristic the native lobby reports.
func _initialize()->void:call_deferred("run")
func buy(b:SiegeMazeBattle,kind:String)->bool:
	if b.gold<int(b.data.towers[kind].cost) or b.towers.size()>=b.guardian_capacity:return false
	var best:=Vector2i(-1,-1);var best_score:float=-1
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var cell:=Vector2i(x,y);var route:=b.candidate_route(cell)
			if route.is_empty():continue
			var score:=float(route.size()-b.path.size())*2.0
			for at in route:
				if Vector2(cell).distance_to(at)<=float(b.data.towers[kind].range):score+=1
			if score>best_score:best_score=score;best=cell
	if best.x<0:return false
	var before:=b.gold;var count:=b.towers.size()
	var expected:=SiegeMazeRouteDelta.compare(b.path,b.candidate_route(best))
	assert(b.place(best,kind) and b.gold==before-int(b.data.towers[kind].cost))
	if count==0:
		assert(expected.new_cells>expected.old_cells and expected.added.size()>0 and expected.removed.size()>0)
		print("CATACOMBS_ANDROID_FIRST ",best.x," ",best.y," ",before," ",b.gold," ",expected.old_cells," ",expected.new_cells," ",expected.added.size()," ",expected.removed.size())
	return true
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeMazeBattle.new(data,true,true)
	for i in range(6):assert(buy(b,"blade"))
	while buy(b,"spirit"):pass
	for wave in range(1,9):
		var forecast:=b.next_wave_forecast();var queue:Array=b.map.waveQueues[wave-1]
		var expected_names:Array[String]=[]
		for kind in queue:
			if kind in SiegeBattle.BOSS_TYPES:expected_names.append(str(b.data.enemies[kind].name))
		assert(forecast.wave==wave and forecast.total==queue.size() and forecast.bosses==expected_names)
		assert(b.begin_wave() and b.next_wave_forecast().is_empty())
		for i in range(20000):
			b.step(1.0/30.0)
			if b.phase!="wave":break
		print("CATACOMBS_ANDROID_REAL ",wave," ",b.phase," ",b.lives," ",b.kills," ",b.longest_route," ",b.gold," towers ",b.towers.size())
		if b.phase=="build":
			while buy(b,"spirit"):pass
		else:break
	assert(b.phase=="won" and b.wave==8 and b.lives>0 and b.longest_route>=50 and b.kills>=78)
	print("NATIVE_MAZE_CATACOMBS_ANDROID_PLAN PASS exact no-spell earned-gold eight-wave Heroic portrait paid build heuristic")
	quit()
