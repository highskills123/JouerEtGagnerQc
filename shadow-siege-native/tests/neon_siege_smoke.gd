extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	for i in range(6):assert(scene.campaign.record_win(i,15,15))
	scene.chosen_difficulty="siege";scene.show_realms();await process_frame
	assert(scene.realm_buttons[6].icon.resource_path.ends_with("neon-harbor-painted.webp"))
	scene.realm_buttons[6].pressed.emit();await process_frame
	assert(scene.field.backdrop_path.ends_with("neon-harbor-painted.webp"))
	var b=scene.battle
	assert(b.alternate_path.size()==15 and b.alternate_path[0]==Vector2(0,7) and b.alternate_path[-1]==b.path[-1])
	assert(b.blocked_cells.size()==4 and DATA.new(d,6,"normal").alternate_path.is_empty())
	assert(not b.place(Vector2i(2,6),"blade"))
	assert(b.move_hero(Vector2i(0,7)))
	var cp=CP.new("user://neon-siege.json");assert(cp.save(b,6,"siege"))
	var recovered=cp.restore_checkpoint(d,25)
	assert(recovered.alternate_path==b.alternate_path and recovered.hero_cell==Vector2(0,7));assert(cp.discard())
	b=DATA.new(d,6,"siege")
	var plan=[[Vector2i(4,5),"spirit"],[Vector2i(7,6),"prism"],[Vector2i(7,4),"frost"],[Vector2i(3,2),"spirit"],[Vector2i(4,3),"flame"],[Vector2i(6,4),"nova"],[Vector2i(7,3),"spirit"],[Vector2i(9,4),"prism"],[Vector2i(4,4),"blade"],[Vector2i(9,3),"frost"],[Vector2i(5,6),"flame"],[Vector2i(6,3),"spirit"]]
	var next:=0
	for wave in range(int(b.map.waves)):
		while next<plan.size():
			var entry:Array=plan[next]
			if b.gold<int(d.towers[entry[1]].cost):break
			assert(b.place(entry[0],entry[1]));next+=1
		for t in b.towers:
			if t.type in ["prism","spirit"] and t.cell.x>=6:b.set_priority(t.cell,"boss")
		if next==plan.size():
			for t in b.towers:
				if t.cell.x>=6:b.upgrade(t.cell)
			for t in b.towers:b.upgrade(t.cell)
		if b.hero_cd<=0:b.move_hero(Vector2i(8,3))
		assert(b.begin_wave())
		for i in range(30000):
			if b.skill_cd<=0:
				for e in b.enemies:
					if e.type=="boss" and e.hp>0 and (e.eclipse_charge>0 or e.boss_phase>=1):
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
	assert(b.phase=="won" and b.wave==15 and b.lives==5)
	print("NATIVE_NEON_SIEGE PASS original harbor art, earned-gold 15-wave 5/10 win with tactical skill use and exact checkpoint")
	quit()
