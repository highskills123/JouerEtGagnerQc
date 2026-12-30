extends SceneTree
func _initialize()->void:call_deferred("run")
func verify_route(b:SiegeMazeBattle)->void:
	assert(b.path[0]==Vector2(SiegeMazeBattle.GATE) and b.path[-1]==Vector2(SiegeMazeBattle.SHRINE))
	var seen:Dictionary={}
	for i in range(b.path.size()):
		var cell:=Vector2i(b.path[i])
		assert(not seen.has(cell) and b.tower_at(cell).is_empty() and not b.maze_blocks.has(cell))
		seen[cell]=true
		if i>0:assert(b.path[i].distance_to(b.path[i-1])==1.0)
func best_pad(b:SiegeMazeBattle,kind:String)->Vector2i:
	var best:=Vector2i(-1,-1);var best_score:float=-1
	var reach:=float(b.data.towers[kind].range)
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var pad:=Vector2i(x,y);var route:=b.candidate_route(pad)
			if route.is_empty():continue
			var value:=float(route.size()-b.path.size())*2.0
			for at in route:
				if Vector2(pad).distance_to(at)<=reach:value+=1.0
			if value>best_score:best_score=value;best=pad
	return best
func ordinary(data:Dictionary)->void:
	var b:=SiegeMazeBattle.new(data)
	for i in range(5):assert(b.place(best_pad(b,"blade"),"blade"))
	for i in range(4):assert(b.place(best_pad(b,"spirit"),"spirit"))
	assert(b.path.size()>16)
	for wave in range(1,6):
		if b.phase=="lost":break
		assert(b.begin_wave())
		for tick in range(8000):
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="build":
			for i in range(3):
				if b.gold>=125 and b.towers.size()<b.guardian_capacity:assert(b.place(best_pad(b,"spirit"),"spirit"))
	assert(b.phase=="won" and b.lives>0 and b.longest_route>16)
	print("MAZE_ORDINARY_REAL five waves, shrine ",b.lives,"/",b.max_lives,", longest actual path ",b.longest_route)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeMazeBattle.new(data);verify_route(b)
	assert(b.path.size()==16 and b.board_extent()==Vector2i(16,11))
	var initial:=b.path.duplicate();var before:=b.gold
	assert(b.place(Vector2i(7,5),"blade") and b.gold==before-int(data.towers.blade.cost))
	assert(b.path.size()>initial.size());verify_route(b)
	# A full vertical obstruction would isolate the gate. Ten actual
	# legal paid towers leave a single opening. The final purchase fails
	# atomically, no cost/placement/route mutation.
	for y in range(11):
		if y in [4,5]:continue
		assert(b.place(Vector2i(7,y),"blade"));verify_route(b)
	var saved:=b.path.duplicate();var gold:=b.gold;var revision:=b.route_revision
	assert(not b.place(Vector2i(7,4),"blade") and b.gold==gold and b.path==saved and b.route_revision==revision)
	assert(not b.place(SiegeMazeBattle.GATE,"blade") and not b.place(SiegeMazeBattle.SHRINE,"blade"))
	assert(b.sell(Vector2i(7,5)) and b.path.size()==16);verify_route(b)
	assert(b.place(Vector2i(7,4),"blade") and b.path.size()==16)
	# Ordinary combat actually travels the player-shaped path; purchase
	# and sale cannot change geometry while enemies are on it.
	assert(b.place(Vector2i(5,5),"blade"))
	var planned:=b.path.duplicate();assert(b.begin_wave())
	assert(not b.place(Vector2i(8,5),"blade") and not b.sell(Vector2i(7,4)) and b.path==planned)
	var observed:=false
	for i in range(5000):
		b.step(1.0/30.0)
		for e in b.enemies:
			var pos:=b.point(e);var cell:=Vector2i(pos.round())
			assert(b.path_cells.has(cell))
			if pos.y!=5.0:observed=true
		if b.phase!="wave":break
	assert(observed and b.path==planned)
	# Generic finder rejects even a synthetic fully blocked bounded grid.
	var wall:Dictionary={}
	for y in range(4):wall[Vector2i(2,y)]=true
	assert(SiegeMazePath.shortest(Vector2i(5,4),Vector2i(0,1),Vector2i(4,1),wall).is_empty())
	var zigzag:=SiegeMazeBattle.new(data)
	for y in range(7):
		if y!=2:assert(zigzag.place(Vector2i(4,y),"blade"))
	for y in range(4,11):
		if y!=8:assert(zigzag.place(Vector2i(11,y),"blade"))
	verify_route(zigzag)
	assert(zigzag.gold==60 and zigzag.path.size()>=24)
	print("MAZE_ZIGZAG_REAL ",zigzag.path.size()," cells from 12 legal starting-budget towers")
	ordinary(data)
	print("NATIVE_MAZE_BATTLE PASS deterministic actual alternate paths, paid construction, rejected full block, sell/reopen and live enemy route")
	quit()
