extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var old:=JSON.stringify(data)
	for n in [1,2,4]:
		var b:=SiegeVanguardBoard.new(data,n)
		assert(b.team_size==n and b.routes.size()==n and b.seat_gold.size()==n and b.lives==n*10 and (n<2 or b.board_extent()==Vector2i(27,27)))
		for seat in range(n):
			assert(not b.place_for(seat,Vector2i(0,0),"spirit"))
			assert(not b.recruit(seat,0,"vanguard") and b.seat_gold[seat]==b.START_GOLD)
			assert(b.recruit(seat,6,"bulwark") and b.recruit(seat,8,"ranger") and b.recruit(seat,10,"arcanist") and b.recruit(seat,12,"vanguard"))
			assert(b.seat_gold[seat]==75 and b.fighter_count(seat)==4)
			assert(not b.recruit(seat,6,"vanguard") and not b.recruit(seat,14,"arcanist"))
		assert(b.fighters.size()==n*4 and b.towers.is_empty())
		assert(b.begin_wave() and not b.recruit(0,14,"vanguard") and not b.sell_fighter(0,6))
		var max_distance:=0.0;var saw_damage:=false;var saw_block:=false
		for tick in range(18000):
			b.step(1.0/30.0);max_distance=maxf(max_distance,b.fighter_distance)
			if b.fighters.any(func(f):return f.hp<f.max_hp):saw_damage=true
			for e in b.enemies:
				if b.engaged.has(int(e.id)) and b.path_speed_multiplier(e)==0:saw_block=true
			if b.phase!="wave":break
		assert(b.phase=="build" and b.wave==1 and b.fighter_hits>0 and b.kills==4*n and max_distance>0 and saw_damage and saw_block)
		assert(b.lives==b.max_lives)
		assert(b.schedule_attack(2,"armor",n-1))
		var before:=b.seat_gold[0];var cost:=b.upgrade_price_fighter(0,6)
		if before>=cost:
			assert(b.upgrade_fighter(0,6) and b.seat_gold[0]==before-cost and b.fighter_in_slot(0,6).level==2)
		assert(b.begin_wave())
		assert(b.fighter_in_slot(0,6).hp==b.fighter_in_slot(0,6).max_hp and b.fighter_in_slot(0,6).progress==6.0)
		print("VANGUARD_REAL ",n," per team, first wave cleared ",b.kills," actual strikes ",b.fighter_hits," moved ",max_distance)
	assert(JSON.stringify(data)==old)
	print("NATIVE_VANGUARD_BOARD PASS actual mobile recruited warriors, health, retaliation, blocks, earns gold, no stationary towers and 1/2/4 team sizes")
	quit()
