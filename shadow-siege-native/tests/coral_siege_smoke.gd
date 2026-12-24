extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	var b=DATA.new(d,22,"siege","akira")
	assert(b.alternate_path.size()==16 and b.alternate_path[0]==Vector2(0,7) and b.alternate_path[-1]==b.path[-1])
	assert(b.blocked_cells.size()==6 and DATA.new(d,22,"hard").alternate_path.is_empty())
	for i in range(b.alternate_path.size()-1):assert(b.alternate_path[i].distance_to(b.alternate_path[i+1])==1.0)
	assert(not b.place(Vector2i(0,6),"blade"))
	assert(b.move_hero(Vector2i(0,7)))
	var cp=CP.new("user://coral-siege.json")
	assert(cp.save(b,22,"siege"))
	var recovered=cp.restore_checkpoint(d,25)
	assert(recovered.alternate_path==b.alternate_path and recovered.hero_cell==Vector2(0,7))
	assert(recovered.path_speed_cells==b.path_speed_cells)
	assert(cp.discard())
	assert(b.path_speed_cells.size()==4 and DATA.new(d,22,"normal").path_speed_cells.is_empty())
	for cell in b.path_speed_cells:assert(b.path_cells.has(cell) and not b.blocked_cells.has(cell))
	assert(b.begin_wave());b.queue.clear();b.hero_attack_cd=100;b.spawn("scout",1);b.spawn("scout",1)
	var fast:Dictionary=b.enemies[0];var sheltered:Dictionary=b.enemies[1]
	fast.progress=2.0;sheltered.progress=12.0
	assert(b.point(fast)==Vector2(2,7) and b.point(sheltered)==Vector2(7,4))
	var pf:float=fast.progress;var ps:float=sheltered.progress
	b.step(.1)
	assert(is_equal_approx(fast.progress-pf,float(d.enemies.scout.speed)*float(b.difficulty.speed)*1.2*.1))
	assert(is_equal_approx(sheltered.progress-ps,float(d.enemies.scout.speed)*float(b.difficulty.speed)*.9*.1))
	b=DATA.new(d,22,"siege","akira")
	var plan=[[Vector2i(2,5),"nova"],[Vector2i(2,4),"spirit"],[Vector2i(4,4),"tide"],[Vector2i(6,7),"prism"],[Vector2i(7,6),"spirit"],[Vector2i(6,1),"thunder"],[Vector2i(7,1),"weaver"],[Vector2i(9,4),"frost"],[Vector2i(2,3),"spirit"],[Vector2i(2,2),"nova"],[Vector2i(0,4),"flame"],[Vector2i(0,2),"spirit"],[Vector2i(9,3),"glacier"],[Vector2i(8,7),"thunder"],[Vector2i(9,7),"exorcist"]]
	var next:=0
	for wave in range(int(b.map.waves)):
		while next<plan.size():
			var entry:Array=plan[next]
			if b.gold<int(d.towers[entry[1]].cost):break
			assert(b.place(entry[0],entry[1]));next+=1
		for t in b.towers:
			if t.type in ["prism","exorcist"]:b.set_priority(t.cell,"support")
			if t.type=="spirit" and t.cell.x>=6:b.set_priority(t.cell,"boss")
		if b.gold>=b.upgrade_price(Vector2i(2,5)) and b.tower_at(Vector2i(2,5)).level<3:b.upgrade(Vector2i(2,5))
		if next==plan.size():
			for t in b.towers:
				if t.cell.x>=6:b.upgrade(t.cell)
			for t in b.towers:b.upgrade(t.cell)
		if wave>=15:
			for entry in [[Vector2i(7,7),"prism"],[Vector2i(9,2),"spirit"],[Vector2i(8,1),"spirit"],[Vector2i(5,2),"nova"],[Vector2i(5,1),"thunder"]]:
				if b.tower_at(entry[0]).is_empty():b.place(entry[0],entry[1])
				else:b.upgrade(entry[0])
		if b.hero_cd<=0:b.move_hero(Vector2i(8,5))
		assert(b.begin_wave())
		for i in range(30000):
			if b.skill_cd<=0:
				for e in b.enemies:
					if e.type in b.BOSS_TYPES and e.hp>0 and (e.eclipse_charge>0 or e.boss_phase>=1 or e.dragon_charge>0):
						b.cast(Vector2i(b.point(e).round()));break
				if b.skill_cd<=0:
					var counts:Dictionary=b.skill_target_counts()
					var best:=Vector2i(-1,-1);var hits:=2
					for c in counts:
						if int(counts[c])>hits:hits=int(counts[c]);best=c
					if best.x>=0:b.cast(best)
			b.step(0.05)
			if b.phase!="wave":break
		if b.phase!="build":break
	print("CORAL RESULT ",b.phase," ",b.wave," ",b.lives," ",b.gold)
	assert(b.phase=="won" and b.wave==42 and b.lives==5)
	print("NATIVE_CORAL_SIEGE PASS forty-two-wave earned-gold win using real boss targeting and hero skill")
	quit()
