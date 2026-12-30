extends SceneTree
func _initialize()->void:call_deferred("run")
func best(b:SiegeElementalCovenantBattle,kind:String)->Vector2i:
	var reach:=float(b.data.towers[kind].range);var result:=Vector2i(-1,-1);var high:=0.0
	for x in range(b.EXTENT.x):
		for y in range(b.EXTENT.y):
			var p:=Vector2i(x,y)
			if b.path_cells.has(p) or b.blocked_cells.has(p) or not b.tower_at(p).is_empty():continue
			var value:=0.0
			for route in [b.path,b.alternate_path]:
				for i in range(route.size()):
					if Vector2(p).distance_to(route[i])<=reach:value+=1.0+float(i)*.0001
			if value>high:high=value;result=p
	return result
func buy(b:SiegeElementalCovenantBattle,id:String)->bool:
	if b.gold<int(b.data.towers[id].cost) or b.towers.size()>=b.guardian_capacity:return false
	var p:=best(b,id);return p.x>=0 and b.place(p,id)
func play(data:Dictionary,hard:bool,first:String,second:String)->void:
	var b:=SiegeElementalCovenantBattle.new(data,"yuki",hard)
	assert(b.school_due() and not b.begin_wave() and not b.place(Vector2i(11,4),"flame"))
	assert(b.choose_school(first) and not b.choose_school(first) and not b.choose_school(second))
	for kind in ["spirit","spirit",b.SCHOOL_KIT[first][0],"blade"]:buy(b,kind)
	var actual_lanes:Dictionary={};var actual_bosses:Dictionary={}
	for w in range(1,11):
		if w==5:
			assert(b.school_due() and not b.begin_wave() and b.choose_school(second) and not b.hybrid().is_empty())
			assert(not b.choose_school("arcane") and b.guardian_access.has(b.hybrid()))
		if w>1:
			var kit:Array=["spirit",b.SCHOOL_KIT[first][0]]
			if w>=5:kit.append_array([b.SCHOOL_KIT[second][0],b.SCHOOL_KIT[second][1],b.hybrid()])
			for kind in kit:buy(b,kind)
			for t in b.towers:
				var price:=b.upgrade_price_for_tower(t)
				if price>0 and b.gold>=price:b.upgrade(t.cell)
		assert(b.begin_wave())
		for i in range(12000):
			if not b.enemies.is_empty():
				var target:Dictionary=b.enemies[0]
				for e in b.enemies:
					if e.type in b.BOSS_TYPES and e.hp>0:target=e;break
					if b.threat_progress(e)>b.threat_progress(target):target=e
				var p:=Vector2i(b.point(target).round())
				if b.hero_cd<=0 and b.hero_cell.distance_to(Vector2(p))>1.0:b.move_hero(p)
				if b.skill_cd<=0:b.cast(p)
				for e in b.enemies:
					actual_lanes[e.lane]=true
					if e.type in b.BOSS_TYPES:actual_bosses[e.type]=true
			b.step(1.0/30.0)
			if b.phase!="wave":break
		print("COVENANT REAL ",hard," ",first,"+",second," ",w," ",b.phase," ",b.lives," links ",b.resonance_count)
		assert(b.phase in ["build","won"])
	assert(b.phase=="won" and b.resonance_count>0 and b.resonance_damage>0 and actual_lanes.size()==2 and actual_bosses.size()>=3 and b.concordance_wards_broken>0)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var before:=JSON.stringify(data)
	# Explicit separate late-preparation rule fixtures for all six pairs,
	# not a claim that each fixture completed the first four waves.
	var hybrids:Dictionary={}
	for i in range(SiegeElementalCovenantBattle.SCHOOLS.size()):
		for j in range(i+1,SiegeElementalCovenantBattle.SCHOOLS.size()):
			var fixture:=SiegeElementalCovenantBattle.new(data)
			assert(fixture.choose_school(fixture.SCHOOLS[j]))
			fixture.wave=4;assert(fixture.choose_school(fixture.SCHOOLS[i]))
			var hybrid:=fixture.hybrid();assert(not hybrid.is_empty() and fixture.guardian_access.has(hybrid));hybrids[hybrid]=true
			assert(fixture.guardian_access.size()==(10 if hybrid=="bell" else 9) and not fixture.choose_school("storm"))
	assert(hybrids.size()==6)
	# Real paid guardian contact fixture at the second attunement.
	var link:=SiegeElementalCovenantBattle.new(data)
	assert(link.choose_school("ember"));link.wave=4;assert(link.choose_school("frost"))
	assert(link.place(Vector2i(11,4),"flame") and link.place(Vector2i(11,6),"frost") and link.place(Vector2i(12,4),"spirit"))
	assert(link.begin_wave());link.queue.clear();link.spawn("prismoracle");var e:Dictionary=link.enemies[0]
	var fire:Dictionary=link.towers[0];var ice:Dictionary=link.towers[1];var neutral:Dictionary=link.towers[2]
	link.tower_hit(fire,e,1.0);link.tower_hit(fire,e,1.0);assert(link.resonance_count==0)
	link.tower_hit(neutral,e,1.0);assert(e.covenant_school=="ember")
	var hp:=float(e.hp)+float(e.shield);link.tower_hit(ice,e,1.0)
	assert(link.resonance_count==1 and link.resonance_damage>0 and float(e.hp)+float(e.shield)<hp)
	assert(link.attack_fx.any(func(fx):return fx.kind=="covenant_link" and fx.school_from=="ember" and fx.school_to=="frost"))
	link.tower_hit(fire,e,1.0);assert(link.resonance_count==1)
	link.step(1.7);assert(float(e.covenant_link_left)<=0.0 and float(e.covenant_contact_left)>0)
	link.tower_hit(ice,e,1.0);assert(link.resonance_count==2)
	link.step(2.6);assert(float(e.covenant_contact_left)<=0.0)
	link.tower_hit(fire,e,1.0);assert(link.resonance_count==2)
	# No prep bonus or purchased/unearned school outside the actual pair.
	assert(not link.place(Vector2i(1,1),"thunder"))
	# Two genuine ten-wave runs with legal resource strategy.
	await play(data,false,"frost","ember");await play(data,true,"storm","arcane")
	var idle:=SiegeElementalCovenantBattle.new(data,"akira",true);assert(idle.choose_school("ember"))
	for w in range(1,5):
		assert(idle.begin_wave())
		for i in range(12000):
			idle.step(1.0/30.0)
			if idle.phase!="wave":break
		if idle.phase=="lost":break
	assert(idle.phase=="lost" and idle.lives==0 and idle.resonance_count==0)
	assert(JSON.stringify(data)==before)
	print("NATIVE_ELEMENTAL_COVENANT PASS two actual ten-wave school strategies, dual lanes, real elemental resonance, hybrid unlock and unchanged campaign")
	quit()
