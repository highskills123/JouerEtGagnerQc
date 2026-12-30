extends SceneTree
func _initialize()->void:call_deferred("run")
func nearest(b:SiegeCoopHeroDefenseBattle,seat:int)->Vector2i:
	var e:Dictionary=b.enemies[0]
	for other in b.enemies:
		if other.hp>0 and (e.hp<=0 or other.progress>e.progress):e=other
	return Vector2i(b.point(e).round())
func play(data:Dictionary,ids:Array[String],hard:bool)->void:
	var b:=SiegeCoopHeroDefenseBattle.new(data,ids,hard)
	var size:=ids.size()
	assert(b.team_size==size and b.seats.size()==size and b.towers.is_empty())
	var initial_gold:=220*size
	var spent:=0
	for i in range(size):
		var s:=b.seat_state(i)
		assert(s.id==ids[i] and s.gold==220 and s.level==1)
		assert(b.seat_equip(i,"edge") and b.seat_equip(i,"focus"));spent+=180
		assert(b.seat_state(i).gold==40 and b.seat_state(i).gear.edge==1)
	assert(not b.seat_equip(-1,"edge") and not b.seat_equip(size,"focus"))
	assert(not b.seat_move(1,Vector2i(0,0)) and not b.seat_cast(1,Vector2i(-1,2)))
	var original:=b.seat_state(0);assert(b.seat_move(1,Vector2i(1,4)))
	assert(b.seat_state(0)==original and not b.seat_move(1,Vector2i(2,4)))
	var snap:=b.seat_state(1);snap.gear.edge=99;assert(b.seat_state(1).gear.edge==1)
	var ice_seen:=false;var sword_seen:=false;var combat_time:float=0.0
	var spawned_ids:Dictionary={}
	for wave in range(1,6):
		assert(b.begin_wave())
		for frame in range(6000):
			if not b.enemies.is_empty():
				for e in b.enemies:spawned_ids[e.id]=true
				var next:=nearest(b,0)
				for i in range(size):
					var s:=b.seat_state(i)
					if s.move_cd<=0 and b.path_cells.has(next) and s.cell!=[next.x,next.y]:b.seat_move(i,next)
					if s.skill_cd<=0 and (b.enemies.size()>=2 or wave>=4):b.seat_cast(i,next)
			b.step(1.0/30.0);combat_time+=1.0/30.0
			for s in b.seats:
				if s.id=="yuki" and not s.shards.is_empty():ice_seen=true
				if s.id=="akira" and not s.swing.is_empty():sword_seen=true
			if b.phase!="wave":break
		if b.phase=="lost":break
		if b.phase=="build":
			for i in range(size):
				for kind in ["edge","focus","stride"]:
					var s:=b.seat_state(i);var price:int=int(b.BASE_COSTS[kind])*(int(s.gear[kind])+1)
					if b.seat_equip(i,kind):spent+=price
	var wallets:=0
	for i in range(size):
		var s:=b.seat_state(i);wallets+=int(s.gold)
		assert(s.level==b.hero_level and s.casts>0 and s.id==ids[i])
	assert(wallets==initial_gold+b.total_earned_gold-spent)
	assert(b.phase=="won" and b.lives>0 and b.kills>0 and b.earned_xp==b.kills*10 and b.towers.is_empty())
	var planned:int=0
	for queue in b.map.waveQueues:planned+=queue.size()
	assert(b.next_enemy_id-1==planned and b.kills<=planned and is_equal_approx(combat_time,b.elapsed))
	assert(ice_seen and sword_seen)
	print("COOP_REAL ",size," heroes on one board, heroic ",hard," ",b.lives,"/",b.max_lives," shrine; ",b.kills," actual kills; earned ",b.total_earned_gold," split gold, ",b.hero_level," team level, ",combat_time," seconds")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var original:=JSON.stringify(data)
	var duo:Array[String]=["akira","yuki"];var squad:Array[String]=["akira","yuki","ren","mira"]
	play(data,duo,false);play(data,squad,true)
	assert(JSON.stringify(data)==original)
	print("NATIVE_COOP_HERO_DEFENSE PASS independent legal commands, exact team gold, one enemy simulation, actual sword/ice and winning shared sanctuary")
	quit()
