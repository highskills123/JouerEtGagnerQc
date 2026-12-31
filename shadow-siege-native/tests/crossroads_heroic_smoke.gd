extends SceneTree
func _initialize()->void:call_deferred("run")
func best(b:SiegeCrossroadsBattle,kind:String)->Vector2i:
	var at:=Vector2i(-1,-1);var best_score:float=-1
	for y in range(b.board_extent().y):
		for x in range(b.board_extent().x):
			var p:=Vector2i(x,y)
			if b.path_cells.has(p) or b.blocked_cells.has(p) or not b.tower_at(p).is_empty():continue
			var score:float=0
			for route in b.corridors:
				for v in route:
					if Vector2(p).distance_to(Vector2(v))<=float(b.data.towers[kind].range):score+=1
			if score>best_score:at=p;best_score=score
	return at
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeCrossroadsBattle.new(data,true)
	assert(b.charge_cap()==1 and b.recharge_interval()==3 and b.path_speed_cells.size()==4)
	# Pure, real first-wave spawn on each chosen route, no fabricated foes.
	var north:=SiegeCrossroadsBattle.new(data,true);assert(north.begin_wave())
	for tick in range(10):north.step(1.0/30.0)
	assert(not north.enemies.is_empty() and north.enemies[0].shield==0)
	var south:=SiegeCrossroadsBattle.new(data,true);assert(south.switch_route() and south.begin_wave())
	for tick in range(10):south.step(1.0/30.0)
	assert(not south.enemies.is_empty() and is_equal_approx(float(south.enemies[0].shield),float(south.enemies[0].max_hp)*b.HEROIC_WARD_FRACTION))
	var speed_seen:=false
	for tick in range(5000):
		north.step(1.0/30.0)
		for e in north.enemies:
			if is_equal_approx(north.path_speed_multiplier(e),b.HEROIC_RUSH_FACTOR):speed_seen=true
		if speed_seen:break
	assert(speed_seen)
	var records:=SiegeCustomRecords.new("user://crossroads-heroic-proof.json")
	assert(not records.record_crossroads(b))
	for w in range(1,9):
		# Use charges only when they arrive, leaving both corridors live.
		if w in [1,4,7]:assert(b.switch_route())
		for kind in ["prism","spirit","frost","spirit","spirit","spirit"]:
			if b.gold>=int(b.data.towers[kind].cost) and b.towers.size()<b.guardian_capacity:assert(b.place(best(b,kind),kind))
		while b.gold>=125 and b.towers.size()<b.guardian_capacity:assert(b.place(best(b,"spirit"),"spirit"))
		var charges:=b.switch_charges;assert(b.begin_wave())
		for tick in range(20000):
			if b.skill_cd<=0 and b.enemies.size()>=2:b.cast(Vector2i(b.point(b.enemies[0]).round()))
			b.step(1.0/30.0)
			if b.phase!="wave":break
		print("CROSSROADS_HEROIC_REAL ",w," ",b.phase," shrine ",b.lives," charges ",b.switch_charges)
		assert(b.phase in ["build","won"])
		if b.phase=="build":assert(b.switch_charges==mini(1,charges+int(w%3==0)))
	assert(b.phase=="won" and b.switches_used==3 and b.launched_routes.has(0) and b.launched_routes.has(1) and b.lives>0)
	assert(records.record_crossroads(b) and not records.record_crossroads(b) and records.get_record("crossroads:heroic").wins==1 and records.get_record("crossroads:heroic").best_switches==3 and records.get_record("crossroads:story").plays==0)
	print("NATIVE_CROSSROADS_HEROIC PASS true north rush and south ward, scarce three charges, real both-route eight-wave Heroic victory and isolated result")
	quit()
