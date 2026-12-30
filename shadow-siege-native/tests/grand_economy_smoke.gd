extends SceneTree
func _initialize()->void:call_deferred("run")
func command(m:SiegeTowerWarsMatch,seat:int,op:String,extra:Dictionary={})->Dictionary:
	var c:=extra.duplicate();c["op"]=op;c["seq"]=m.next_seq[seat]
	if m.action_tick[seat]==m.tick and m.action_count[seat]>=m.ACTIONS_PER_TICK:m.advance_tick()
	return m.submit(seat,c)
func best(b:SiegeSharedBoard,local:int,kind:String)->Vector2i:
	var found:=Vector2i(-1,-1);var high:=0.0;var reach:=float(b.data.towers[kind].range)
	for x in range(b.extent.x):
		for y in range(b.extent.y):
			var p:=Vector2i(x,y)
			if not b.can_build_for(local,p) or not b.tower_at(p).is_empty():continue
			var points:=0.0
			for lane in range(b.team_size):
				for at in b.routes[lane]:
					if Vector2(p).distance_to(at)<=reach:points+=1.0 if lane==local else .35
			if points>high:high=points;found=p
	return found
func build_initial(m:SiegeTowerWarsMatch,seat:int)->void:
	var b:=m.boards[m.team_of(seat)];var local:=seat%m.team_size
	for kind in ["frost","spirit","spirit","spirit"]:
		var at:=best(b,local,kind);assert(at.x>=0 and command(m,seat,"place",{"kind":kind,"x":at.x,"y":at.y}).ok)
func defend(m:SiegeTowerWarsMatch,seat:int)->void:
	var b:=m.boards[m.team_of(seat)];var local:=seat%m.team_size
	for kind in ["spirit","flame","spirit","frost","spirit","flame","spirit","spirit"]:
		if b.owned_count(local)>=b.PLAYER_TOWER_CAP:break
		if b.seat_gold[local]<int(b.data.towers[kind].cost):continue
		var at:=best(b,local,kind)
		if at.x>=0:assert(command(m,seat,"place",{"kind":kind,"x":at.x,"y":at.y}).ok)
	for t in b.towers:
		if int(b.owner_by_tower[t.id])!=local:continue
		while b.upgrade_price_for_tower(t)>0 and b.seat_gold[local]>=b.upgrade_price_for_tower(t):
			assert(command(m,seat,"upgrade",{"x":t.cell.x,"y":t.cell.y}).ok)
func clear_wave(m:SiegeWarEconomyMatch)->void:
	for seat in range(m.team_size*2):assert(command(m,seat,"ready").ok)
	for i in range(9000):
		m.advance_tick()
		if m.finished or (m.phase=="build" and m.ready.is_empty()):return
	assert(false,"wave did not resolve")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var stable:=JSON.stringify(catalog)
	var classic:=SiegeWarEconomyMatch.new(catalog,4)
	var m:=SiegeGrandEconomyMatch.new(catalog);var a:=m.boards[0];var b:=m.boards[1]
	assert(m.team_size==4 and a.extent==Vector2i(27,27) and a.path.size()==24 and a.map.waves==8 and classic.boards[0].map.waves==6)
	assert(a.routes.size()==4 and a.max_lives==40 and a.path_cells.size()==4*23+1 and a.routes==b.routes)
	var geometry:=SiegeSharedProjection.geometry(a)
	assert(SiegeSharedWire.geometry(geometry,4) and not SiegeSharedWire.geometry(geometry,2))
	var wrong:=geometry.duplicate(true);wrong.waves=6;assert(not SiegeSharedWire.geometry(wrong,4))
	wrong=geometry.duplicate(true);wrong.name=SiegeWarEconomyBoard.ECONOMY_NAME;assert(not SiegeSharedWire.geometry(wrong,4))
	var first:=SiegeSharedProjection.snapshot(m,0)
	assert(SiegeSharedWire.frame(first,geometry))
	var fake:=first.duplicate(true);fake.tower_wars.ruleset=SiegeWarEconomyMatch.ECONOMY_RULESET;assert(not SiegeSharedWire.frame(fake,geometry))
	fake=first.duplicate(true);fake.erase("tower_wars");assert(not SiegeSharedWire.frame(fake,geometry))
	fake=first.duplicate(true);fake.tower_wars.income=61;assert(not SiegeSharedWire.frame(fake,geometry))

	for i in range(4):
		for j in range(1,a.routes[i].size()):
			var delta:Vector2=a.routes[i][j]-a.routes[i][j-1];assert(absf(delta.x)+absf(delta.y)==1)
		assert(a.routes[i][-1]==Vector2(13,13))
	for seat in range(8):build_initial(m,seat)
	assert(not command(m,0,"send",{"kind":"scout","gate":0}).ok)
	clear_wave(m);assert(m.phase=="build" and a.wave==1 and b.wave==1)
	for number in range(2,9):
		for seat in [0,4]:
			var side:=m.team_of(seat);var local:=int(seat)%4
			var board:=m.boards[side]
			if board.seat_gold[local]>=int(SiegeTowerWarsMatch.PRICES.scout):
				var before:=int(board.seat_gold[local]);assert(command(m,seat,"send",{"kind":"scout","gate":(number-2)%4}).ok)
				assert(board.seat_gold[local]==before-int(SiegeTowerWarsMatch.PRICES.scout))
		assert(m.wars_view(0).ruleset==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET)
		for seat in range(8):defend(m,seat)
		clear_wave(m)
		if m.finished:break
		assert(a.wave==number and b.wave==number)
		for seat in [0,4]:assert(SiegeSharedWire.frame(SiegeSharedProjection.snapshot(m,seat),geometry))

	assert(m.finished and m.result.ruleset==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET and m.result.arena=="grand_economy")
	var last:=SiegeSharedProjection.snapshot(m,0)
	assert(SiegeSharedWire.frame(last,geometry) and SiegeSharedWire.result(m.result,last))
	var invalid:=m.result.duplicate(true);invalid.arena="grand";assert(not SiegeSharedWire.result(invalid,last))
	invalid=m.result.duplicate(true);invalid.ruleset=SiegeWarEconomyMatch.ECONOMY_RULESET;assert(not SiegeSharedWire.result(invalid,last))
	fake=last.duplicate(true);fake.tower_wars.income_paid=421;assert(not SiegeSharedWire.frame(fake,geometry))

	print("REAL_GRAND_ECONOMY ",m.result," income ",m.income_paid)
	assert(m.result.team_scores[0][0]==8 and m.result.team_scores[1][0]==8 and m.result.team_scores[0][1]>0 and m.result.team_scores[1][1]>0)
	assert(m.income_rates[0]==60 and m.income_rates[4]==60 and m.income_paid[0]>0 and m.income_paid[4]==m.income_paid[0])
	assert(classic.boards[0].extent==Vector2i(21,21) and classic.boards[0].map.waves==6 and JSON.stringify(catalog)==stable)
	var weak:=SiegeGrandEconomyMatch.new(catalog)
	for seat in range(8):
		var board:=weak.boards[weak.team_of(seat)]
		var at:=best(board,seat%4,"blade")
		assert(command(weak,seat,"place",{"kind":"blade","x":at.x,"y":at.y}).ok)
	for wave in range(8):
		clear_wave(weak)
		if weak.finished:break
	assert(weak.finished and weak.boards[0].phase=="lost" and weak.boards[1].phase=="lost" and weak.boards[0].wave<8)
	print("REAL_GRAND_ECONOMY_UNPREPARED defeat wave ",weak.boards[0].wave)
	print("NATIVE_GRAND_ECONOMY PASS larger shared four-player territory, eight genuine waves, legal directed sends and actual earned payouts")
	quit()
