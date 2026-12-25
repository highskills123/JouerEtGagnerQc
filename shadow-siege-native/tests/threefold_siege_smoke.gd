extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(d,24,"siege","akira")
	var original=DATA.new(d,24,"nightmare","akira")
	assert(b.path==original.path and b.alternate_path.size()==14 and b.alternate_path.back()==b.path.back())
	assert(b.blocked_cells.size()==6 and b.guardian_capacity==24 and b.alternating_pressure)
	assert(not b.place(Vector2i(9,1),"spirit"))
	assert(b.place(Vector2i(8,1),"spirit"))
	assert(is_equal_approx(b.guardian_range(b.tower_at(Vector2i(8,1))),2.65*1.12))
	assert(b.place(Vector2i(8,3),"frost"))
	assert(is_equal_approx(b.guardian_interval(b.tower_at(Vector2i(8,3))),0.88*0.9))
	assert(b.place(Vector2i(8,2),"prism"))
	assert(is_equal_approx(b.guardian_shield_multiplier(b.tower_at(Vector2i(8,2))),float(d.towers.prism.shieldMultiplier)*1.20))
	var cp=CP.new("user://threefold-siege-legacy-test.json")
	var legacy=DATA.new(d,24,"siege","akira",true)
	assert(legacy.alternate_path.is_empty() and legacy.place(Vector2i(9,1),"spirit"))
	var snapshot:Dictionary=cp.capture(legacy,24,"siege")
	assert(snapshot.siege_layout=="single")
	var restored=cp.decode(snapshot,d,25)
	assert(restored and restored.alternate_path.is_empty() and restored.tower_at(Vector2i(9,1)).type=="spirit")
	snapshot.erase("siege_layout")
	restored=cp.decode(snapshot,d,25)
	assert(restored and restored.alternate_path.is_empty() and restored.tower_at(Vector2i(9,1)).type=="spirit")
	var dual=cp.decode(cp.capture(b,24,"siege"),d,25)
	assert(dual and dual.alternate_path==b.alternate_path and dual.towers.size()==3)
	assert(dual.begin_wave())
	var lanes:Dictionary={}
	for i in range(250):
		dual.step(0.05)
		for e in dual.enemies:lanes[e.lane]=true
		if lanes.size()==2:break
	assert(lanes.has(0) and lanes.has(1))
	var motion=DATA.new(d,24,"siege","akira")
	assert(motion.begin_wave());motion.queue.clear();motion.hero_attack_cd=100
	motion.spawn("scout",1);motion.spawn("scout",1)
	var fast:Dictionary=motion.enemies[0];var slow:Dictionary=motion.enemies[1]
	fast.progress=1.0;slow.progress=7.0
	assert(motion.point(fast)==Vector2(8,0) and motion.point(slow)==Vector2(6,4))
	var pf:float=fast.progress;var ps:float=slow.progress
	motion.step(0.1)
	assert(is_equal_approx(fast.progress-pf,float(d.enemies.scout.speed)*float(motion.difficulty.speed)*1.15*0.1))
	assert(is_equal_approx(slow.progress-ps,float(d.enemies.scout.speed)*float(motion.difficulty.speed)*0.85*0.1))
	var undefended=DATA.new(d,24,"siege","akira")
	for wave in range(5):
		assert(undefended.begin_wave())
		for i in range(30000):
			undefended.step(0.05)
			if undefended.phase!="wave":break
		if undefended.phase!="build":break
	assert(undefended.phase=="lost")
	b=DATA.new(d,24,"siege","akira")
	var plan=[[Vector2i(8,1),"spirit"],[Vector2i(8,2),"prism"],[Vector2i(8,3),"spirit"],[Vector2i(4,3),"thunder"],[Vector2i(4,2),"nova"],[Vector2i(2,2),"spirit"],[Vector2i(9,2),"frost"],[Vector2i(6,6),"nova"],[Vector2i(4,5),"prism"],[Vector2i(2,3),"flame"],[Vector2i(2,4),"tide"],[Vector2i(6,7),"spirit"],[Vector2i(7,7),"exorcist"],[Vector2i(0,4),"frost"],[Vector2i(2,5),"thunder"],[Vector2i(4,0),"spirit"],[Vector2i(2,0),"spirit"],[Vector2i(9,7),"thunder"],[Vector2i(0,3),"nova"],[Vector2i(3,0),"exorcist"],[Vector2i(0,7),"flame"],[Vector2i(4,7),"prism"]]
	var next:=0
	for wave in range(int(b.map.waves)):
		while next<plan.size():
			var item:Array=plan[next];next+=1
			if not b.tower_at(item[0]).is_empty():continue
			if b.gold<int(d.towers[item[1]].cost):
				next-=1;break
			assert(b.place(item[0],item[1]))
		for t in b.towers:
			if t.type in ["prism","exorcist"]:b.set_priority(t.cell,"support")
			if t.type=="spirit" and t.cell.x>=6:b.set_priority(t.cell,"boss")
		for t in b.towers:
			if t.cell in [Vector2i(8,1),Vector2i(8,2),Vector2i(8,3),Vector2i(4,3),Vector2i(4,2),Vector2i(6,6)]:b.upgrade(t.cell)
		for t in b.towers:b.upgrade(t.cell)
		if b.hero_cd<=0:b.move_hero(Vector2i(9,4))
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
	assert(b.phase=="won" and b.wave==46 and b.lives==1 and b.oracle_seals_broken==3)
	print("NATIVE_THREEFOLD_SIEGE PASS old single save, all three tactical pad kinds, dual lanes, real road speed, undefended defeat and earned-gold 46-wave finale victory")
	quit()
