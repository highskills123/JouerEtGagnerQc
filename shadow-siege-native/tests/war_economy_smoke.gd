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
func play(data:Dictionary,size:int)->void:
	var m:=SiegeWarEconomyMatch.new(data,size);var a:=m.boards[0];var b:=m.boards[1]
	var geometry:=SiegeSharedProjection.geometry(a);assert(SiegeSharedWire.geometry(geometry,size))
	var wrong:=geometry.duplicate(true);wrong.waves=3;assert(not SiegeSharedWire.geometry(wrong,size))
	var initial:=SiegeSharedProjection.snapshot(m,0);assert(SiegeSharedWire.frame(initial,geometry))
	var bad:=initial.duplicate(true);bad.tower_wars.income=61;assert(not SiegeSharedWire.frame(bad,geometry))
	bad=initial.duplicate(true);bad.tower_wars.rival_income=10;assert(not SiegeSharedWire.frame(bad,geometry))
	bad=initial.duplicate(true);bad.erase("tower_wars");assert(not SiegeSharedWire.frame(bad,geometry))
	assert(a.map.waves==6 and m.tick_limit()==720*30)
	for seat in range(size*2):build_initial(m,seat)
	assert(not command(m,0,"send",{"kind":"scout","gate":0}).ok and m.income_rates[0]==0)
	clear_wave(m);assert(m.phase=="build" and a.wave==1 and b.wave==1 and m.income_paid[0]==0)
	var initial_preview:=SiegeSharedLobby.economy_send_preview(m.wars_view(0),"scout",6)
	assert(initial_preview=={"rate":12,"eligible_clears":4,"max_additional_gold":48})
	var original_delta:=a.seat_gold[0]-a.seat_gold[1]
	var price:=int(SiegeTowerWarsMatch.PRICES.scout);var old:=a.seat_gold[0]
	assert(command(m,0,"send",{"kind":"scout","gate":0}).ok and a.seat_gold[0]==old-price and m.income_rates[0]==12)
	assert(command(m,0,"send",{"kind":"scout","gate":size-1}).ok and a.seat_gold[0]==old-2*price and m.income_rates[0]==24)
	assert(not command(m,0,"send",{"kind":"scout","gate":0}).ok and m.income_rates[0]==24)
	assert(m.wars_view(0).income==24 and m.wars_view(1).income==0)
	assert(SiegeSharedWire.frame(SiegeSharedProjection.snapshot(m,0),geometry))
	# Symmetric opposing sends prevent a trivial asymmetric gold comparison.
	assert(command(m,size,"send",{"kind":"scout","gate":0}).ok)
	assert(command(m,size,"send",{"kind":"scout","gate":size-1}).ok)
	clear_wave(m);assert(m.phase=="build" and a.wave==2 and m.income_paid[0]==24 and m.income_paid[size]==24)
	assert(a.seat_gold[0]-a.seat_gold[1]==original_delta-2*price+24)
	var paid:=m.income_paid.duplicate()
	for i in range(10):m.advance_tick()
	assert(m.income_paid==paid)
	var terminal:Dictionary={}
	for number in range(3,7):
		if number==4:
			var capped_preview:=SiegeSharedLobby.economy_send_preview(m.wars_view(0),"hound",6)
			assert(capped_preview=={"rate":12,"eligible_clears":2,"max_additional_gold":24})
		if number==3 or number==4:
			for seat in [0,size]:
				var board:=m.boards[m.team_of(seat)]
				var local:int=int(seat)%size
				for kind in ["scout","scout"]:
					if board.seat_gold[local]>=price:assert(command(m,seat,"send",{"kind":kind,"gate":local}).ok)
		if number==4:
			var near_cap:=SiegeSharedLobby.economy_send_preview(m.wars_view(0),"hound",6)
			assert(near_cap.rate==0 and near_cap.eligible_clears==2 and near_cap.max_additional_gold==0)
		if number==6:
			var final_preview:=SiegeSharedLobby.economy_send_preview(m.wars_view(1),"scout",6)
			assert(final_preview.rate==12 and final_preview.eligible_clears==0 and final_preview.max_additional_gold==0)
		for seat in range(size*2):defend(m,seat)
		clear_wave(m)
		if m.finished:terminal=m.result;break
	assert(not terminal.is_empty() and terminal.ruleset==SiegeWarEconomyMatch.ECONOMY_RULESET)
	assert(m.income_rates[0]==60 and m.income_rates[size]==60 and m.income_paid[0]==192 and m.income_paid[size]==192 and m.income_paid[1]==0)
	var final:=SiegeSharedProjection.snapshot(m,0)
	assert(SiegeSharedWire.frame(final,geometry) and SiegeSharedWire.result(terminal,final))
	var fake:=terminal.duplicate(true);fake.ruleset=SiegeTowerWarsMatch.RULESET;assert(not SiegeSharedWire.result(fake,final))
	var ending_income:=m.income_paid.duplicate()
	m.advance_tick();assert(m.income_paid==ending_income)
	assert(terminal.team_scores[0][0]==6 and terminal.team_scores[1][0]==6,"real six-wave final required")
	assert(terminal.team_scores[0][1]>0 and terminal.team_scores[1][1]>0)
	var debrief:=SiegeSharedMatchDebrief.new()
	root.add_child(debrief)
	assert(debrief.present(terminal,final,false) and debrief.headline.text=="DRAW" and not is_instance_valid(debrief.replay_button))
	assert(debrief.result_mode=="EMBER EXCHANGE" and debrief.own_label.text=="%dW  •  %dHP  •  %dKO"%terminal.team_scores[0] and debrief.rival_label.text=="%dW  •  %dHP  •  %dKO"%terminal.team_scores[1])
	assert(debrief.detail_label.text.contains("Your income earned: 192G") and debrief.result_text.contains("PRIVATE TEST") and not debrief.result_text.contains("Personal offline"))
	var rejected:=SiegeSharedMatchDebrief.new()
	assert(not rejected.present(fake,final,false) and rejected.get_child_count()==0)
	rejected.free();debrief.free()
	print("WAR_ECONOMY_REAL ",size,"v",size," ",terminal," income paid ",m.income_paid)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var old:=SiegeTowerWarsMatch.new(catalog,4)
	assert(old.boards[0].map.waves==3 and old.wars_view(0).ruleset==SiegeTowerWarsMatch.RULESET)
	play(catalog,2);play(catalog,4)
	assert(old.boards[0].map.waves==3)
	print("NATIVE_WAR_ECONOMY PASS actual legal paid sends, bounded earned income, no duplicate or rival wallet mutation, real six-wave 2v2/4v4")
	quit()
