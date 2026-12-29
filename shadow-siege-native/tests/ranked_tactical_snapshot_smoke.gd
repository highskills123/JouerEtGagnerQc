extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=SiegeRankedDuel.new(data)
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(690,552)
	var b:=duel.boards[0]
	var pad:=Vector2i(1,3)
	assert(duel.submit(0,{"seq":0,"op":"place","kind":"spirit","x":pad.x,"y":pad.y}).ok)
	var state:=duel.state_for(0)
	var tower:Dictionary=state.towers[0]
	var cost:int=tower.upgrade_cost
	assert(is_equal_approx(tower.range,b.guardian_range(b.towers[0])) and cost==b.upgrade_price(pad) and tower.sell_value==b.sell_value(pad))
	arena.selected=pad;arena.apply_snapshot(state)
	assert(is_equal_approx(arena.selected_range(),tower.range) and arena.clip_contents)
	var gold:int=state.gold
	duel.advance_tick()
	assert(duel.submit(0,{"seq":1,"op":"upgrade","x":pad.x,"y":pad.y}).ok)
	state=duel.state_for(0);var upgraded:Dictionary=state.towers[0]
	assert(state.gold==gold-cost and upgraded.level==2 and upgraded.range>tower.range and upgraded.sell_value>tower.sell_value)
	arena.apply_snapshot(state)
	assert(is_equal_approx(arena.selected_range(),b.guardian_range(b.towers[0])))
	var refund:int=upgraded.sell_value;gold=int(state.gold)
	duel.advance_tick()
	assert(duel.submit(0,{"seq":2,"op":"sell","x":pad.x,"y":pad.y}).ok)
	state=duel.state_for(0);arena.apply_snapshot(state)
	assert(state.gold==gold+refund and state.towers.is_empty() and arena.selected_range()==0.0)
	assert(duel.state_for(1).towers.is_empty() and duel.state_for(1).gold==720)
	arena.queue_free();await process_frame
	print("NATIVE_RANKED_TACTICAL_SNAPSHOT PASS real guardian range, upgrade price and refund, actual authorized upgrade and sale, opponent isolated")
	quit()
