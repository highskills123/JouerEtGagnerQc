extends SceneTree
func _initialize()->void:call_deferred("run")
func best(b:SiegeAbyssalBattle,kind:String)->Vector2i:
	var reach:=float(b.data.towers[kind].range)
	var cell:=Vector2i(-1,-1);var value:=0.0
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var p:=Vector2i(x,y)
			if b.path_cells.has(p) or b.blocked_cells.has(p) or not b.tower_at(p).is_empty():continue
			var score:=0.0
			for route in [b.path,b.alternate_path]:
				for i in range(route.size()):
					if Vector2(p).distance_to(route[i])<=reach:score+=1.0+float(route.size()-i)*.001
			if score>value:cell=p;value=score
	return cell
func buy(b:SiegeAbyssalBattle,kind:String)->bool:
	if b.gold<int(b.data.towers[kind].cost) or b.towers.size()>=b.guardian_capacity:return false
	var cell:=best(b,kind)
	return cell.x>=0 and b.place(cell,kind)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var original:=JSON.stringify(data)
	var b:=SiegeAbyssalBattle.new(data,"yuki")
	for route in [b.path,b.alternate_path]:
		assert(route.back()==Vector2(SiegeAbyssalBattle.SHRINE))
		for i in range(1,route.size()):assert(route[i].distance_to(route[i-1])==1.0)
	assert(b.path[0]!=b.alternate_path[0] and b.board_extent()==Vector2i(17,11))
	assert(b.omen(1)=="RUSH" and b.omen(2)=="BASTION" and b.omen(3)=="COVEN")
	assert("swift" in b.wave_queue(1) and "shield" in b.wave_queue(2) and "warden" in b.wave_queue(3))
	assert("tempest" in b.wave_queue(5) and "sovereign" in b.wave_queue(10) and b.wave_queue(201).size()<=49 and b.wave_queue(205).back() in b.BOSSES and b.wave_queue(500).back() in b.BOSSES)
	assert(not b.salvage("reinforce") and not b.place(Vector2i(b.path[0]),"spirit"))
	for kind in ["spirit","spirit","frost","flame","blade"]:assert(buy(b,kind))
	var lane_hits:Dictionary={};var bosses:Dictionary={}
	for w in range(1,16):
		if b.reward_pending:
			assert(not b.begin_wave())
			var g:=b.gold;var hp:=b.lives
			if hp<b.max_lives:
				assert(b.salvage("repair") and b.lives==mini(b.max_lives,hp+3) and b.gold==g)
			else:
				assert(not b.salvage("repair"))
				assert(b.salvage("reinforce") and b.gold==g+180)
			assert(not b.salvage("reinforce"))
		if w>1:
			for kind in ["spirit","prism","frost","flame"]:buy(b,kind)
			for t in b.towers:
				if b.upgrade_price_for_tower(t)>0 and b.gold>=b.upgrade_price_for_tower(t):b.upgrade(t.cell)
		var counts:=b.upcoming_lane_counts()
		assert(counts[0]>0 and counts[1]>0 and counts[0]+counts[1]==b.wave_queue(w).size())
		assert(b.begin_wave() and b.wave==w and b.map.waves==w+1)
		assert(not b.place(Vector2i(0,0),"blade"))
		for i in range(12000):
			if b.skill_cd<=0 and not b.enemies.is_empty():
				var target:Dictionary=b.enemies[0]
				for e in b.enemies:
					if b.threat_progress(e)>b.threat_progress(target):target=e
				b.cast(Vector2i(b.point(target).round()))
			b.step(1.0/30.0)
			for e in b.enemies:
				lane_hits[e.lane]=true
				if e.type in b.BOSSES:bosses[e.type]=true
			if b.phase!="wave":break
		print("ABYSSAL REAL WAVE ",w," ",b.phase," shrine ",b.lives," gold ",b.gold," guardians ",b.towers.size())
		assert(b.phase=="build" and b.cleared==w)
	assert(b.reward_pending and b.reward_claims==2 and lane_hits.size()==2 and bosses.has("tempest") and bosses.has("sovereign") and bosses.has("prismoracle"))
	assert(b.salvage("reinforce") and b.reward_claims==3)
	# Separate boundary fixture: advance to the 201st actual planned wave
	# and verify no artificial terminal win. This is not a 201-wave playthrough.
	var late:=SiegeAbyssalBattle.new(data)
	late.wave=200;late.cleared=200;late.map.waves=201
	assert(late.begin_wave() and late.wave==201 and late.map.waves==202 and late.queue.size()<=49)
	late.step(.15);assert(late.enemies.size()>0 and late.phase=="wave")
	# An actual unprepared Heroic defense fails naturally, not via injected HP.
	var idle:=SiegeAbyssalBattle.new(data,"akira",true)
	assert(idle.lives==12 and idle.gold==550 and idle.map.scale>b.map.scale and idle.wave_queue(1).size()>b.wave_queue(1).size())
	for w in range(1,6):
		assert(idle.begin_wave())
		for i in range(12000):
			idle.step(1.0/30.0)
			if idle.phase!="wave":break
		if idle.phase=="lost":break
	assert(idle.phase=="lost" and idle.cleared<5 and not idle.reward_pending)
	print("ABYSSAL HEROIC UNPREPARED LOST wave ",idle.wave," cleared ",idle.cleared)
	assert(JSON.stringify(data)==original)
	print("NATIVE_ABYSSAL_BATTLE PASS actual fifteen-wave survival, two real routes, genuine rotating bosses and one earned salvage per milestone; separate post-200 boundary")
	quit()
