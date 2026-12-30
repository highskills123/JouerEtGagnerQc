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
	var geo:=SiegeSharedProjection.geometry(m.boards[0]);assert(SiegeSharedWire.geometry(geo,4))
	var bad_g:=geo.duplicate(true);bad_g.waves=3;assert(not SiegeSharedWire.geometry(bad_g,4))
	var bad_s:=SiegeSharedProjection.snapshot(m,0);bad_s.erase("marathon");assert(not SiegeSharedWire.frame(bad_s,geo))
	bad_s=SiegeSharedProjection.snapshot(old,0);bad_s.marathon=true;assert(not SiegeSharedWire.frame(bad_s,SiegeSharedProjection.geometry(old.boards[0])))
	var arena:=SiegeSharedArena.new();root.add_child(arena);arena.size=Vector2(680,680);await process_frame
	assert(arena.setup(geo) and arena.terrain.art.resource_path==SiegeSharedTerrain.GRAND_ART)
	var waves:Dictionary={}
	var saw_boss_gate:=false
	for tick in range(m.tick_limit()):
		if m.phase=="build":
			if not waves.has(m.boards[0].wave):
				waves[m.boards[0].wave]=true
				for seat in range(8):prepare(m,seat)
				for seat in range(8):assert(send(m,seat,"ready"))
		m.advance_tick()
		if tick%90==0:
			assert(arena.apply_frame(SiegeSharedProjection.snapshot(m,0)))
			var actual:int=arena.state.enemies.filter(func(e):return e.kind=="sovereign" and float(e.hp)>0).size()
			assert(arena.active_boss_count==actual)
			for lane in range(4):assert(arena.boss_lanes[lane]==arena.state.enemies.filter(func(e):return e.kind=="sovereign" and int(e.lane)==lane and float(e.hp)>0).size())
			if actual>0:
				assert(arena.boss_gate_caption().begins_with("BOSS • G"));saw_boss_gate=true
			else:assert(arena.boss_gate_caption().is_empty())
		if m.finished:break
	assert(m.finished and m.winner==-1 and m.result.arena=="grand_marathon" and m.result.reason=="battle_complete")
	assert(m.result.team_scores==[[8,40,238],[8,40,238]] and waves.size()==8 and m.boards[0].towers.size()==48 and m.boards[1].towers.size()==48)
	assert(m.combat_ticks[0]==m.combat_ticks[1] and saw_boss_gate)
	var final:=SiegeSharedProjection.snapshot(m,0);assert(arena.apply_frame(final) and SiegeSharedWire.result(m.result,final))
	var false_result:=m.result.duplicate(true);false_result.arena="grand";assert(not SiegeSharedWire.result(false_result,final))
	var forged:=final.duplicate(true);forged.wave=9;assert(not SiegeSharedWire.frame(forged,geo))
	var rec:=SiegeCustomRecords.new("user://grand-marathon-match.json")
	assert(rec.record_team(m) and not rec.record_team(m))
	assert(rec.get_record("shared:marathon:4").best_waves==8 and rec.get_record("shared:marathon:4").draws==1 and rec.get_record("shared:grand:4").plays==0)
	assert(SiegeCustomRecords.new("user://grand-marathon-match.json").get_record("shared:marathon:4")==rec.get_record("shared:marathon:4"))
	assert(not rec.update("shared:grand:4","win",8,40,238,0,0,100))
	arena.queue_free();await process_frame
	print("NATIVE_GRAND_MARATHON_MATCH PASS eight seats, 96 real paid towers, eight full waves, actual symmetric draw ",m.result)
	quit()
