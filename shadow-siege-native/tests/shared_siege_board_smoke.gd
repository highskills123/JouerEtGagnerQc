extends SceneTree
func _initialize()->void:call_deferred("run")
func play(catalog:Dictionary,size:int)->void:
	var b:=SiegeSharedBoard.new(catalog,size)
	assert(b.board_extent()==(Vector2i(17,13) if size==2 else Vector2i(21,21)))
	assert(b.routes.size()==size and b.lives==size*10)
	var entrances:Dictionary={}
	for route in b.routes:
		assert(route[-1]==Vector2(b.shrine) and route.size()==b.routes[0].size())
		entrances[route[0]]=true
		for i in range(1,route.size()):
			assert(route[i].distance_to(route[i-1])==1.0 and b.path_cells.has(Vector2i(route[i])))
	assert(entrances.size()==size and b.upcoming_lane_counts().size()==size)
	var a:=b.shrine+Vector2i(-1,-1);var c:=b.shrine+Vector2i(1,-1)
	# Opposite players cannot build in the other's distant sector, nor sell
	# each other's purchased tower in the genuine shared central plaza.
	assert(not b.place_for(0,Vector2i(b.extent.x-2,b.shrine.y+2),"spirit"))
	assert(b.place_for(0,a,"prism") and b.place_for(1,c,"prism"))
	var pads:Array[Vector2i]=[a,c]
	if size==4:
		pads.append(b.shrine+Vector2i(1,1));pads.append(b.shrine+Vector2i(-1,1))
		for seat in range(2,4):assert(b.place_for(seat,pads[seat],"prism"))
	assert(b.seat_gold.all(func(amount):return amount==620) and b.towers.size()==size)
	assert(not b.place_for(1,a,"prism") and not b.upgrade_for(1,a) and not b.sell_for(1,a))
	assert(b.owns(0,a) and b.owns(1,c))
	assert(b.begin_wave())
	# Deterministic boss-contact fixture: all damage is applied by the real
	# tower simulation to one living enemy, not separate copied lane bosses.
	b.queue.clear();b.spawn("sovereign",0)
	var boss:Dictionary=b.enemies[0];boss.progress=float(b.routes[0].size()-1)-.5;boss.hp=5000;boss.max_hp=5000;boss.shield=0
	b.hero_attack_cd=999
	b.step(.03)
	assert(boss.hp<5000 and b.attack_fx.size()>=2)
	var sources:Dictionary={}
	for fx in b.attack_fx:
		if str(fx.get("kind",""))=="prism_beam":sources[fx.get("origin")]=true
	for pad in pads:assert(sources.has(Vector2(pad)))
	# The same real enemy reaching the common shrine reduces the one shared
	# life pool, regardless of seat; per-gate accounting stays distinct.
	b.enemies.clear();b.spawn("scout",size-1)
	var scout:Dictionary=b.enemies[0];scout.progress=float(b.routes[-1].size()-1)-.001
	var before:=b.lives
	b.step(.2)
	assert(b.lives<before and b.shrine_loss_by_gate[size-1]==before-b.lives)
	for i in range(size-1):assert(b.shrine_loss_by_gate[i]==0)
	assert(b.gold==0 and b.seat_gold.all(func(amount):return amount==b.seat_gold[0]))
	print("SHARED_BOARD_REAL ",size," players, ",b.extent," grid, one shrine, actual common boss contact")
func ordinary(catalog:Dictionary,size:int)->void:
	var b:=SiegeSharedBoard.new(catalog,size)
	# Real legal starting budgets, no modified health, timing, or queues.
	for seat in range(size):
		for purchase in range(5):
			var best:=Vector2i(-1,-1);var best_score:float=-1
			for x in range(b.extent.x):
				for y in range(b.extent.y):
					var cell:=Vector2i(x,y)
					if not b.can_build_for(seat,cell) or not b.tower_at(cell).is_empty():continue
					var score:float=0
					for at in b.routes[seat]:
						if Vector2(cell).distance_to(at)<=2.65:score+=1.0
					if score>best_score:best_score=score;best=cell
			assert(best_score>0 and b.place_for(seat,best,"spirit"))
		assert(b.seat_gold[seat]==95)
	var seen:Dictionary={};var boss_seen:=false
	for wave in range(1,4):
		if b.phase=="lost":break
		assert(b.begin_wave())
		for tick in range(5000):
			b.step(1.0/30.0)
			for e in b.enemies:
				seen[int(e.lane)]=true
				if e.type=="sovereign":boss_seen=true
			if b.phase!="wave":break
		assert(b.phase in ["build","won"])
	assert(b.phase=="won" and seen.size()==size and boss_seen)
	assert(b.seat_gold.all(func(amount):return amount==b.seat_gold[0]))
	print("SHARED_BOARD_ORDINARY ",size," players, genuine three-wave win, ",b.lives,"/",b.max_lives," shrine, shared boss appeared")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	play(catalog,2);play(catalog,4);ordinary(catalog,2);ordinary(catalog,4)
	print("NATIVE_SHARED_SIEGE_BOARD PASS true contiguous shared grid and real cooperative tower contact")
	quit()
