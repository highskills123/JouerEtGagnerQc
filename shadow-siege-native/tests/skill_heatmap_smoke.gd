extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	scene.launch.pressed.emit();b.queue.clear()
	for i in range(4):b.spawn("scout")
	b.enemies[0].progress=1.3
	b.enemies[1].progress=2.0
	b.enemies[2].progress=3.7
	b.enemies[3].progress=12.0
	scene.skill_button.pressed.emit()
	var counts:Dictionary=b.skill_target_counts()
	var max_count:int=0
	for y in range(8):
		for x in range(10):
			var cell:=Vector2i(x,y)
			var n:int=b.skill_targets(cell).size()
			assert(int(counts.get(cell,0))==n)
			max_count=maxi(max_count,n)
	assert(max_count==3 and scene.battle_hint().contains("3 foes"))
	assert(scene.field.highlighted_cells().size()==counts.size())
	var best:Vector2i
	for tile in counts:
		if counts[tile]==3:best=tile;break
	scene._tile(best)
	assert(b.skill_cd>0 and scene.mode=="build" and b.skill_target_counts().is_empty())
	assert(b.enemies[3].hp==b.enemies[3].max_hp)
	print("NATIVE_SKILL_HEATMAP PASS exact live counts, optimal target and cast, cooldown clear")
	quit()
