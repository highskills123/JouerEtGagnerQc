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
	var b:=SiegeAbyssalBattle.new(data,"yuki")
	# No towers in wave one: allow real monsters to reach the shrine.
	for w in range(1,11):
		if w==6:
			assert(b.reward_pending and b.lives==12)
			var before:=b.gold
			assert(b.salvage("repair") and b.lives==15 and b.gold==before and not b.reward_pending)
			assert(not b.salvage("reinforce"))
		if w>1:
			for kind in ["spirit","prism","frost","flame"]:buy(b,kind)
			for t in b.towers:
				if b.upgrade_price_for_tower(t)>0 and b.gold>=b.upgrade_price_for_tower(t):b.upgrade(t.cell)
		assert(b.begin_wave())
		for i in range(12000):
			if b.skill_cd<=0 and not b.enemies.is_empty():
				var target:Dictionary=b.enemies[0]
				for e in b.enemies:
					if b.threat_progress(e)>b.threat_progress(target):target=e
				b.cast(Vector2i(b.point(target).round()))
			b.step(1.0/30.0)
			if b.phase!="wave":break
		assert(b.phase=="build" and b.cleared==w)
		if w==1:assert(b.lives<b.max_lives and b.towers.is_empty())
	assert(b.reward_pending and b.reward_history[5]=="repair")
	var gold:=b.gold;var lives:=b.lives
	assert(b.salvage("reinforce") and b.gold==gold+180 and b.lives==lives and b.reward_history[10]=="reinforce")
	assert(not b.salvage("repair"))
	print("NATIVE_ABYSSAL_SALVAGE PASS real unprepared opening leaks, real five-wave repair 12 to 15, earned gold alternative at ten and no duplicate claims")
	quit()
