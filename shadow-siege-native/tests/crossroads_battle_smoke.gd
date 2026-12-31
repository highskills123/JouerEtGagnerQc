extends SceneTree
func _initialize()->void:call_deferred("run")
func best(b:SiegeCrossroadsBattle,kind:String)->Vector2i:
	var reach:=float(b.data.towers[kind].range)
	var best_cell:=Vector2i(-1,-1);var score:float=-1
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var p:=Vector2i(x,y)
			if b.path_cells.has(p) or b.blocked_cells.has(p) or not b.tower_at(p).is_empty():continue
			var both:=0
			for route in b.corridors:
				for cell in route:
					if Vector2(p).distance_to(Vector2(cell))<=reach:both+=1
			if float(both)>score:best_cell=p;score=both
	return best_cell
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var before:String=JSON.stringify(data)
	var b:=SiegeCrossroadsBattle.new(data)
	assert(b.board_extent()==Vector2i(17,13) and b.corridors.size()==2 and b.corridors[0].size()==b.corridors[1].size())
	for route in b.corridors:
		assert(route[0]==SiegeCrossroadsBattle.GATE and route[-1]==SiegeCrossroadsBattle.SHRINE)
		for i in range(1,route.size()):assert((route[i]-route[i-1]).length_squared()==1 and b.path_cells.has(route[i]))
	var gold:=b.gold
	assert(not b.place(Vector2i(3,10),"spirit") and not b.place(Vector2i(3,2),"spirit") and b.gold==gold)
	assert(b.route_forecast().side==0 and b.route_forecast().switch_available)
	assert(b.switch_route() and b.selected_route==1 and b.switch_charges==0 and b.switches_used==1 and b.gold==gold)
	assert(not b.switch_route() and b.switch_charges==0 and not b.route_forecast().switch_available)
	var orig:=b.path.duplicate()
	for i in range(6):assert(b.place(best(b,"spirit"),"spirit"))
	var seen:Dictionary={}
	for w in range(1,9):
		if w>1:
			assert(b.selected_route==(w-1)%2)
			if w in [3,5]:
				assert(b.switch_charges>=1 and b.switch_route() and not b.switch_route())
			while b.gold>=125 and b.towers.size()<b.guardian_capacity:assert(b.place(best(b,"spirit"),"spirit"))
		var active:=b.selected_route;var old_charges:=b.switch_charges
		assert(b.begin_wave() and not b.switch_route() and b.switch_charges==old_charges and b.route_forecast().is_empty())
		if w==1:assert(b.path==orig)
		for tick in range(16000):
			for e in b.enemies:
				assert(b.enemy_route(e)==b.path)
				seen[e.type]=true
			if b.skill_cd<=0 and b.enemies.size()>=2:b.cast(Vector2i(b.point(b.enemies[0]).round()))
			b.step(1.0/30.0)
			if b.phase!="wave":break
		assert(b.phase in ["build","won"])
		if b.phase=="build":assert(b.switch_charges==mini(b.MAX_CHARGES,old_charges+int(w%2==0)))
		print("CROSSROADS_REAL ",w," side ",active," shrine ",b.lives," charges ",b.switch_charges," kills ",b.kills)
	assert(b.phase=="won" and b.wave==8 and b.switches_used==3 and b.launched_routes.size()==8 and seen.has("tempest") and seen.has("archivist") and seen.has("sovereign"))
	# Separate undefended real waves prove both actual corridors are traversed,
	# even when the successful defense intercepts the main horde early.
	for side in [0,1]:
		var walk:=SiegeCrossroadsBattle.new(data)
		if side==1:assert(walk.switch_route())
		assert(walk.begin_wave())
		var reached:=false;var target:=2 if side==0 else 10
		for tick in range(3000):
			walk.step(1.0/30.0)
			for e in walk.enemies:
				if roundi(walk.point(e).y)==target:reached=true
			if reached:break
		assert(reached and walk.selected_route==side)
	var hard:=SiegeCrossroadsBattle.new(data,true)
	assert(hard.heroic and hard.lives==12 and hard.guardian_capacity==24 and hard.map.scale>b.map.scale and hard.route_forecast().foes==8)
	for i in range(16000):
		if hard.phase=="build":assert(hard.begin_wave())
		hard.step(1.0/30.0)
		if hard.phase=="lost":break
	assert(hard.phase=="lost")
	var charges:=hard.switch_charges;assert(not hard.switch_route() and hard.switch_charges==charges)
	assert(JSON.stringify(data)==before)
	print("NATIVE_CROSSROADS_BATTLE PASS genuine alternating routes, scarce preparation-only earned charges, real eight-wave combat, no shared catalog mutation")
	quit()
