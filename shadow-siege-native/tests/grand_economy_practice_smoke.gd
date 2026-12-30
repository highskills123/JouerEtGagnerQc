extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var p:=SiegeTowerWarsPracticeClient.new("user://unused-grand-economy-token.json")
	p.initialize_practice(data)
	assert(p.request_grand_economy_practice() and p.game is SiegeGrandEconomyMatch and p.ws==null and p.shared_geometry.waves==8)
	var game:=p.game
	assert(not p.request_grand_economy_practice() and not p.request_economy_practice(4))
	assert(SiegeSharedWire.geometry(p.shared_geometry,4) and SiegeSharedWire.frame(p.shared_state,p.shared_geometry))
	for kind in ["frost","spirit","spirit","spirit","flame"]:
		if game.boards[0].seat_gold[0]<int(data.towers[kind].cost):continue
		for cell in p.ranked_pads(game.boards[0],0,kind):
			if game.boards[0].tower_at(cell).is_empty():
				assert(p.shared_action("place",{"kind":kind,"x":cell.x,"y":cell.y}));break
	var sent:=false;var received:=false;var paid:=false
	for i in range(SiegeGrandEconomyMatch.GRAND_ECONOMY_TICKS):
		if p.game==null:break
		var b:=game.boards[0]
		if game.phase=="build" and not game.ready.has(0):
			if b.wave>0:
				if not sent:
					assert(p.shared_action("send",{"kind":"scout","gate":3}));sent=true
				for tower in b.towers:
					if int(b.owner_by_tower[tower.id])!=0:continue
					var price:=b.upgrade_price_for_tower(tower)
					if price>=0 and b.seat_gold[0]>=price:p.shared_action("upgrade",{"x":tower.cell.x,"y":tower.cell.y})
				if b.owned_count(0)<b.PLAYER_TOWER_CAP:
					for cell in p.ranked_pads(b,0,"spirit"):
						if b.tower_at(cell).is_empty() and b.seat_gold[0]>=int(data.towers.spirit.cost):
							p.shared_action("place",{"kind":"spirit","x":cell.x,"y":cell.y});break
			p.shared_action("ready")
		p.advance_local(1.0/30.0)
		if p.game!=null:
			if p.shared_state.enemies.any(func(e):return e.get("sent",false)):received=true
			if int(p.shared_state.tower_wars.income_paid)>0:paid=true
	assert(game.finished and p.game==null and p.record_saved and sent and received and paid)
	assert(SiegeSharedWire.result(p.shared_result,p.shared_state) and p.shared_result.ruleset==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET)
	var row:=p.records.get_record("wars:economy:grand:4")
	assert(row.plays==1 and row.best_waves==int(p.shared_result.team_scores[0][0]) and p.records.get_record("wars:economy:4").plays==0)
	assert(p.records.get_record("wars:4").plays==0 and p.records.get_record("shared:grand:4").plays==0)
	var restored:=SiegeCustomRecords.new("user://grand-economy-restored.json")
	assert(restored.import_backup(p.records.export_backup()).ok and restored.get_record("wars:economy:grand:4")==row)
	assert(SiegeCustomRecords.max_waves("wars:economy:grand:4")==8 and SiegeCustomRecords.max_waves("wars:economy:4")==6)
	print("REAL_GRAND_ECONOMY_PRACTICE ",p.shared_result," ",row," incoming ",received," paid ",paid)
	assert(p.request_economy_practice(4) and not p.game is SiegeGrandEconomyMatch and p.shared_geometry.waves==6)
	p.close()
	print("NATIVE_GRAND_ECONOMY_PRACTICE PASS actual eight-seat local economy rehearsal, genuine sends and income, separate record and classic return")
	quit()
