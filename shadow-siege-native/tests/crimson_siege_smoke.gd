extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	var b=DATA.new(d,2,"siege")
	assert(b.alternate_path.size()==12 and b.alternate_path[0]==Vector2(0,0) and b.alternate_path[-1]==b.path[-1])
	assert(b.blocked_cells.size()==4 and DATA.new(d,2,"nightmare").alternate_path.is_empty())
	for i in range(b.alternate_path.size()-1):assert(b.alternate_path[i].distance_to(b.alternate_path[i+1])==1.0)
	var gold:int=b.gold
	assert(not b.place(Vector2i(3,2),"blade") and b.gold==gold)
	assert(b.move_hero(Vector2i(6,0)))
	var cp=CP.new("user://crimson-siege.json")
	assert(cp.save(b,2,"siege"))
	var recovered=cp.restore_checkpoint(d,25)
	assert(recovered.alternate_path==b.alternate_path and recovered.hero_cell==Vector2(6,0))
	assert(cp.discard())
	b=DATA.new(d,2,"siege")
	var plan=[[Vector2i(6,3),"spirit"],[Vector2i(1,4),"frost"],[Vector2i(3,3),"spirit"],[Vector2i(7,1),"prism"],[Vector2i(4,3),"flame"],[Vector2i(6,4),"nova"],[Vector2i(7,3),"spirit"],[Vector2i(4,4),"frost"],[Vector2i(7,4),"prism"],[Vector2i(3,4),"blade"]]
	var next:=0
	for wave in range(int(b.map.waves)):
		while next<plan.size():
			var entry:Array=plan[next]
			if b.gold<int(d.towers[entry[1]].cost):break
			assert(b.place(entry[0],entry[1]));next+=1
		if next==plan.size():
			for t in b.towers:b.upgrade(t.cell)
		assert(b.begin_wave())
		for i in range(30000):
			b.step(0.05)
			if b.phase!="wave":break
		if b.phase!="build":break
	assert(b.phase=="won" and b.wave==10 and b.lives==3)
	print("NATIVE_CRIMSON_SIEGE PASS authentic 10-wave dual-lane win with 3/10, exact checkpoint and blocked pads")
	quit()
