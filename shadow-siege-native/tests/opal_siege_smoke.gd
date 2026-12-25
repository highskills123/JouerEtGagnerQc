extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(d,23,"siege","akira")
	var original=DATA.new(d,23,"nightmare","akira")
	assert(b.path==original.path and b.alternate_path.size()==14 and b.alternate_path.back()==b.path.back())
	assert(b.blocked_cells.size()==6 and b.guardian_capacity==22 and b.alternating_pressure)
	assert(b.planned_lane(0,4)==0 and b.planned_lane(0,5)==1)
	assert(not b.place(Vector2i(2,1),"spirit"))
	assert(b.place(Vector2i(4,2),"spirit"))
	assert(is_equal_approx(b.guardian_range(b.tower_at(Vector2i(4,2))),2.65*1.15))
	assert(b.place(Vector2i(2,3),"spirit"))
	assert(is_equal_approx(b.guardian_range(b.tower_at(Vector2i(2,3))),2.65*0.85))
	var cp=CP.new("user://opal-siege-legacy-test.json")
	var legacy=DATA.new(d,23,"siege","akira",true)
	assert(legacy.alternate_path.is_empty() and legacy.place(Vector2i(2,1),"spirit"))
	var snapshot:Dictionary=cp.capture(legacy,23,"siege")
	assert(snapshot.siege_layout=="single")
	var restored=cp.decode(snapshot,d,25)
	assert(restored and restored.alternate_path.is_empty() and restored.tower_at(Vector2i(2,1)).type=="spirit")
	snapshot.erase("siege_layout")
	restored=cp.decode(snapshot,d,25)
	assert(restored and restored.alternate_path.is_empty() and restored.tower_at(Vector2i(2,1)).type=="spirit")
	var dual=cp.decode(cp.capture(b,23,"siege"),d,25)
	assert(dual and dual.alternate_path==b.alternate_path and dual.towers.size()==2)
	assert(dual.begin_wave())
	var lanes:Dictionary={}
	for i in range(250):
		dual.step(0.05)
		for e in dual.enemies:lanes[e.lane]=true
		if lanes.size()==2:break
	assert(lanes.has(0) and lanes.has(1))
	# No defense loses; no artificially gifted gold, lives or damage.
	var undefended=DATA.new(d,23,"siege","akira")
	for wave in range(5):
		assert(undefended.begin_wave())
		for i in range(30000):
			undefended.step(0.05)
			if undefended.phase!="wave":break
		if undefended.phase!="build":break
	assert(undefended.phase=="lost")
	b=DATA.new(d,23,"siege","akira")
	var plan=[[Vector2i(1,1),"spirit"],[Vector2i(2,2),"thunder"],[Vector2i(4,2),"nova"],[Vector2i(6,4),"spirit"],[Vector2i(7,0),"spirit"],[Vector2i(8,0),"frost"],[Vector2i(4,3),"flame"],[Vector2i(8,5),"nova"],[Vector2i(9,2),"spirit"],[Vector2i(2,4),"thunder"],[Vector2i(6,6),"prism"],[Vector2i(4,4),"tide"],[Vector2i(7,6),"spirit"],[Vector2i(8,6),"weaver"],[Vector2i(2,5),"nova"],[Vector2i(0,4),"frost"],[Vector2i(9,1),"thunder"],[Vector2i(9,6),"exorcist"],[Vector2i(6,7),"prism"],[Vector2i(7,7),"spirit"],[Vector2i(9,7),"frost"],[Vector2i(2,7),"nova"]]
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
			if t.cell in [Vector2i(1,1),Vector2i(2,2),Vector2i(4,2),Vector2i(6,4),Vector2i(7,0),Vector2i(8,5)]:b.upgrade(t.cell)
		for t in b.towers:b.upgrade(t.cell)
		if b.hero_cd<=0:b.move_hero(Vector2i(8,4))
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
	assert(b.phase=="won" and b.wave==44 and b.lives==10)
	print("NATIVE_OPAL_SIEGE PASS legacy single saves, both live entrances and focus pads; unprotected defeat and full earned-gold 44-wave victory")
	quit()
