extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	var b=DATA.new(d,9,"siege")
	assert(b.terrain_ranges.size()==4 and DATA.new(d,9,"normal").terrain_ranges.is_empty() and DATA.new(d,9,"siege","akira",true).terrain_ranges.is_empty())
	for c in b.terrain_ranges:assert(not b.path_cells.has(c) and not b.blocked_cells.has(c))
	assert(b.place(Vector2i(4,3),"spirit") and b.place(Vector2i(7,5),"spirit"))
	var focus:Dictionary=b.tower_at(Vector2i(4,3))
	var weak:Dictionary=b.tower_at(Vector2i(7,5))
	assert(is_equal_approx(b.guardian_range(focus),2.65*1.15))
	assert(is_equal_approx(b.guardian_range(weak),2.65*0.8))
	var cp=CP.new("user://crystal-terrain.json")
	assert(cp.save(b,9,"siege"))
	var restored=cp.restore_checkpoint(d,25)
	assert(restored.terrain_ranges==b.terrain_ranges and restored.towers.size()==2)
	assert(is_equal_approx(restored.guardian_range(restored.towers[0]),b.guardian_range(focus)))
	assert(cp.discard())
	assert(b.begin_wave());b.queue.clear();b.spawn("scout")
	var enemy:Dictionary=b.enemies[0]
	# Enemy on the first lane, about 2.97 tiles from focus position. Real targeting
	# must honor actual effective range, not merely the UI label.
	enemy.progress=1.2
	assert(b.point(enemy).distance_to(Vector2(focus.cell))>2.65)
	assert(b.target_for(focus).id==enemy.id)
	# Prove the weakened placement rejects a foe 2.24 tiles away.
	enemy.progress=19.0
	assert(b.point(enemy).distance_to(Vector2(weak.cell))>b.guardian_range(weak))
	assert(b.target_for(weak).is_empty())
	for i in range(9):assert(scene.campaign.record_win(i,15,15))
	scene.chosen_difficulty="siege";scene.start(9);await process_frame
	assert(scene.battle.place(Vector2i(4,3),"spirit"))
	scene.selected=Vector2i(4,3);scene.update_hud()
	assert("CRYSTAL +15%" in scene.tower_info.text)
	print("NATIVE_CRYSTAL_TERRAIN PASS actual range multipliers and restored terrain; previous modes unaffected")
	quit()
