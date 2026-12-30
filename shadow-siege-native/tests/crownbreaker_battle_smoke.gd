extends SceneTree
func _initialize()->void:call_deferred("run")
func best(b:SiegeCrownbreakerBattle,kind:String)->Vector2i:
	var reach:=float(b.data.towers[kind].range);var result:=Vector2i(-1,-1);var score:=0.0
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var p:=Vector2i(x,y)
			if b.path_cells.has(p) or b.blocked_cells.has(p) or not b.tower_at(p).is_empty():continue
			var n:=0.0
			for i in range(b.path.size()):
				if Vector2(p).distance_to(b.path[i])<=reach:n+=1.0+float(b.path.size()-i)*.001
			if n>score:score=n;result=p
	return result
func buy(b:SiegeCrownbreakerBattle,kind:String)->bool:
	if b.gold<int(b.data.towers[kind].cost) or b.towers.size()>=b.guardian_capacity:return false
	var p:=best(b,kind);return p.x>=0 and b.place(p,kind)
func play(data:Dictionary,hard:bool)->void:
	var b:=SiegeCrownbreakerBattle.new(data,"akira",hard)
	assert(b.EXTENT==Vector2i(15,9) and b.BOSSES.size()==6 and b.next_boss()=="tempest")
	for i in range(1,b.path.size()):assert(b.path[i].distance_to(b.path[i-1])==1.0)
	for kind in ["spirit","spirit","frost","flame"]:buy(b,kind)
	var casts:=0;var moves:=0;var saw_boss:Dictionary={};var renew_used:=false
	for w in range(1,7):
		if b.reward_pending:
			assert(not b.begin_wave())
			var gold:=b.gold
			if not renew_used and (b.skill_cd>0 or b.hero_cd>0):
				assert(b.claim_relic("renew") and b.skill_cd==0 and b.hero_cd==0 and b.gold==gold)
				renew_used=true;assert(not b.claim_relic("war_chest"))
			else:
				assert(b.claim_relic("war_chest") and b.gold==gold+160 and not b.claim_relic("renew"))
		if w>1:
			for kind in ["spirit","prism","frost","nova","flame"]:buy(b,kind)
			for t in b.towers:
				var price:=b.upgrade_price_for_tower(t)
				if price>0 and b.gold>=price:b.upgrade(t.cell)
		assert(b.next_boss()==b.BOSSES[w-1] and b.begin_wave())
		for i in range(18000):
			var target:Dictionary={}
			for e in b.enemies:
				if e.type in b.BOSSES and e.hp>0:target=e;saw_boss[e.type]=true;break
			if target.is_empty() and not b.enemies.is_empty():target=b.enemies[0]
			if not target.is_empty():
				var p:=Vector2i(b.point(target).round())
				if b.hero_cd<=0 and b.hero_cell.distance_to(Vector2(p))>1.0 and b.move_hero(p):moves+=1
				if b.skill_cd<=0 and b.cast(p):casts+=1
			b.step(1.0/30.0)
			if b.phase!="wave":break
		print("CROWN REAL ",hard," wave ",w," ",b.phase," shrine ",b.lives," bosses ",b.defeated_bosses.size())
		assert(b.phase in ["build","won"] and b.cleared==w and b.defeated_bosses.has(b.BOSSES[w-1]))
	assert(b.phase=="won" and saw_boss.size()==6 and b.defeated_bosses.size()==6 and b.claimed.size()==5 and casts>0 and moves>0 and renew_used)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var before:=JSON.stringify(data)
	await play(data,false);await play(data,true)
	var idle:=SiegeCrownbreakerBattle.new(data,"akira",true)
	assert(idle.begin_wave())
	for i in range(10000):
		idle.step(1.0/30.0)
		if idle.phase!="wave":break
	assert(idle.phase=="lost" and idle.lives==0 and idle.defeated_bosses.is_empty() and not idle.reward_pending)
	assert(JSON.stringify(data)==before)
	print("NATIVE_CROWN_BREAKER PASS actual six-boss Story and Heroic formations, movement and spell contacts, five earned choices, lethal actual boss leak, no catalogue mutation")
	quit()
