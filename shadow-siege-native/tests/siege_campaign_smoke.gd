extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	for realm in [0,1]:
		var old=DATA.new(d,realm,"nightmare")
		var b=DATA.new(d,realm,"siege")
		assert(old.alternate_path.is_empty() and old.blocked_cells.is_empty())
		assert(b.alternate_path.size()>5 and b.alternate_path[-1]==b.path[-1] and b.alternate_path[0]!=b.path[0])
		assert(b.max_lives==10 and b.difficulty.hp==1.45)
		for i in range(b.alternate_path.size()-1):assert(b.alternate_path[i].distance_to(b.alternate_path[i+1])==1)
		var gold:int=b.gold
		for cell in b.blocked_cells:assert(not b.place(cell,"blade"))
		assert(b.gold==gold)
		var pad:=Vector2i(4,2) if realm==0 else Vector2i(5,2)
		assert(b.place(pad,"spirit"))
		assert(b.move_hero(Vector2i(b.alternate_path[0])))
		var cp=CP.new("user://siege-checkpoint-%d.json" % realm)
		var raw:Dictionary=cp.capture(b,realm,"siege")
		assert(not raw.is_empty() and cp.save(b,realm,"siege"))
		var restored=cp.restore_checkpoint(d,25)
		assert(restored and restored.alternate_path==b.alternate_path and restored.hero_cell==b.hero_cell and restored.towers.size()==1)
		var bad:Dictionary=raw.duplicate(true)
		var blocked:Vector2i=b.blocked_cells.keys()[0]
		bad.towers[0].cell=[blocked.x,blocked.y]
		assert(cp.decode(bad,d,25)==null)
		assert(restored.begin_wave())
		restored.queue.clear();restored.spawn("scout");restored.spawn("swift")
		assert(restored.point(restored.enemies[0])==restored.path[0] and restored.point(restored.enemies[1])==restored.alternate_path[0])
		assert(cp.discard())
	# Real full 10-wave reference campaigns, no artificial lives or gold.
	for realm in [0,1]:
		var b=DATA.new(d,realm,"siege")
		var plan:Array
		if realm==0:plan=[[Vector2i(4,2),"spirit"],[Vector2i(2,3),"frost"],[Vector2i(1,3),"blade"],[Vector2i(7,2),"prism"],[Vector2i(5,2),"spirit"],[Vector2i(7,0),"frost"],[Vector2i(4,3),"flame"],[Vector2i(7,4),"spirit"],[Vector2i(5,3),"nova"],[Vector2i(8,2),"blade"]]
		else:plan=[[Vector2i(7,7),"spirit"],[Vector2i(3,2),"frost"],[Vector2i(6,3),"prism"],[Vector2i(8,1),"spirit"],[Vector2i(7,2),"frost"],[Vector2i(2,2),"flame"],[Vector2i(6,5),"spirit"],[Vector2i(5,4),"nova"],[Vector2i(6,2),"blade"]]
		var next:=0
		for wave in range(int(b.map.waves)):
			while next<plan.size():
				var entry:Array=plan[next]
				if b.gold<int(d.towers[entry[1]].cost):break
				assert(b.place(entry[0],entry[1]));next+=1
			if next==plan.size():
				for tower in b.towers:b.upgrade(tower.cell)
			if realm==1:
				if b.hero_cd<=0:b.move_hero(Vector2i(7,3))
			assert(b.begin_wave())
			for i in range(30000):
				b.step(0.05)
				if b.phase!="wave":break
			if b.phase!="build":break
		assert(b.phase=="won" and b.wave==10 and b.lives==(10 if realm==0 else 5))
	scene.home_modes.pressed.emit();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.adventure_difficulty_buttons.siege.pressed.emit()
	assert("Dual routes" in scene.adventure_difficulty_detail.text)
	scene.show_menu();await process_frame;scene.home_play.pressed.emit();await process_frame
	assert(scene.battle.difficulty.name=="Siege" and scene.battle.alternate_path.size()==11)
	print("NATIVE_SIEGE_CAMPAIGN PASS real new campaign variants, alternate lane checkpoints, blocked pad refusal, prior geometry immutable")
	quit()
