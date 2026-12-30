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
func send(m:SiegeSharedMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var cmd:=extra.duplicate();cmd["op"]=op;cmd["seq"]=m.next_seq[seat]
	# Exercise real sequenced authoritative inputs without bypassing the
	# six-command-per-seat-per-tick limit.
	if m.action_tick[seat]==m.tick and m.action_count[seat]>=m.ACTIONS_PER_TICK:m.advance_tick()
	return m.submit(seat,cmd).ok
func prepare(m:SiegeSharedMatch,seat:int)->void:
	var b:=m.boards[m.team_of(seat)];var local:=seat%4
	for kind in ["frost","spirit","spirit","spirit","spirit","flame","spirit","frost","flame","spirit","spirit","spirit"]:
		if b.owned_count(local)>=b.PLAYER_TOWER_CAP:break
		if b.seat_gold[local]<int(b.data.towers[kind].cost):continue
		var p:=best(b,local,kind)
		if p.x>=0:assert(send(m,seat,"place",{"x":p.x,"y":p.y,"kind":kind}))
	for t in b.towers:
		if int(b.owner_by_tower[t.id])!=local:continue
		while b.upgrade_price_for_tower(t)>0 and b.seat_gold[local]>=b.upgrade_price_for_tower(t):
			assert(send(m,seat,"upgrade",{"x":t.cell.x,"y":t.cell.y}))
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var old:=SiegeSharedMatch.new(catalog,4,true);var m:=SiegeSharedMatch.new(catalog,4,true,true)
	assert(old.tick_limit()==360*30 and old.boards[0].map.waves==3 and not old.grand_marathon)
	assert(m.tick_limit()==900*30 and m.boards[0].map.waves==8 and m.boards[1].map.waves==8 and m.grand_marathon)
	var waves:Dictionary={}
	for tick in range(m.tick_limit()):
		if m.phase=="build":
			if not waves.has(m.boards[0].wave):
				waves[m.boards[0].wave]=true
				for seat in range(8):prepare(m,seat)
				for seat in range(8):assert(send(m,seat,"ready"))
		m.advance_tick()
		if m.finished:break
	assert(m.finished and m.winner==-1 and m.result.arena=="grand_marathon" and m.result.reason=="battle_complete")
	assert(m.result.team_scores==[[8,40,238],[8,40,238]] and waves.size()==8 and m.boards[0].towers.size()==48 and m.boards[1].towers.size()==48)
	assert(m.combat_ticks[0]==m.combat_ticks[1])
	print("NATIVE_GRAND_MARATHON_MATCH PASS eight seats, 96 real paid towers, eight full waves, actual symmetric draw ",m.result)
	quit()
