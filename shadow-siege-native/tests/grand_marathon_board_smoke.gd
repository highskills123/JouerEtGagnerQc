extends SceneTree
func _initialize()->void:call_deferred("run")
func best(b:SiegeSharedBoard,seat:int,kind:String)->Vector2i:
	var cell:=Vector2i(-1,-1);var high:float=0;var reach:=float(b.data.towers[kind].range)
	for x in range(b.extent.x):
		for y in range(b.extent.y):
			var p:=Vector2i(x,y)
			if not b.can_build_for(seat,p) or not b.tower_at(p).is_empty():continue
			var score:=0.0
			for lane in range(b.team_size):
				for at in b.routes[lane]:
					if Vector2(p).distance_to(at)<=reach:score+=1.0 if lane==seat else .35
			if score>high:high=score;cell=p
	return cell
func build_for(b:SiegeSharedBoard,seat:int)->void:
	for kind in ["frost","spirit","spirit","spirit","spirit","flame","spirit","frost","flame","spirit","spirit","spirit"]:
		if b.owned_count(seat)>=b.PLAYER_TOWER_CAP:break
		if b.seat_gold[seat]<int(b.data.towers[kind].cost):continue
		var p:=best(b,seat,kind)
		if p.x>=0:assert(b.place_for(seat,p,kind))
	for t in b.towers:
		if int(b.owner_by_tower[t.id])!=seat:continue
		while b.upgrade_price_for_tower(t)>0 and b.seat_gold[seat]>=b.upgrade_price_for_tower(t):
			assert(b.upgrade_for(seat,t.cell))
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var original:=JSON.stringify(catalog)
	var standard:=SiegeGrandSharedBoard.new(catalog);var b:=SiegeGrandMarathonBoard.new(catalog)
	assert(standard.map.waves==3 and b.map.waves==8 and standard.routes==b.routes and b.max_lives==40)
	assert(standard.map.waveQueues.size()==3 and b.map.waveQueues.size()==8)
	for seat in range(4):assert(b.seat_gold[seat]==720)
	var total_planned:=0;var waves_seen:=0;var bosses:Dictionary={};var lanes:Dictionary={}
	for number in range(1,9):
		for seat in range(4):build_for(b,seat)
		assert(b.phase=="build" and b.begin_wave() and b.wave==number)
		total_planned+=b.queue.size()
		for tick in range(6000):
			var live:Array=b.enemies.duplicate()
			for e in live:
				lanes[e.lane]=true
				if e.type=="sovereign":bosses[e.id]=true
			b.step(1.0/30)
			if b.phase!="wave":break
		assert(b.phase in ["build","won"],"Marathon lost or stalled on wave %d"%number)
		waves_seen+=1
		print("MARATHON_WAVE ",number," lives ",b.lives," KOs ",b.kills," formation ",b.towers.size())
	assert(waves_seen==8 and b.phase=="won" and b.lives>0 and b.kills>100 and bosses.size()>=4 and lanes.size()==4)
	assert(total_planned==b.kills and JSON.stringify(catalog)==original and standard.map.waves==3)
	var unprepared:=SiegeGrandMarathonBoard.new(catalog)
	for number in range(1,9):
		if not unprepared.begin_wave():break
		for tick in range(6000):
			unprepared.step(1.0/30)
			if unprepared.phase!="wave":break
		if unprepared.phase=="lost":break
	assert(unprepared.phase=="lost" and unprepared.lives==0 and unprepared.wave<8)
	print("MARATHON_UNDEFENDED actual defeat ",unprepared.wave,"/8")
	print("NATIVE_GRAND_MARATHON PASS ",b.lives,"/40 shrine, ",b.kills," earned kills, ",bosses.size()," real bosses, ",b.towers.size()," legally bought towers, all eight waves")
	quit()
