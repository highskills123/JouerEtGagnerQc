extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	var b=DATA.new(d,15,"siege")
	assert(b.terrain_intervals.size()==4 and DATA.new(d,15,"normal").terrain_intervals.is_empty() and DATA.new(d,15,"siege","akira",true).terrain_intervals.is_empty())
	for cell in b.terrain_intervals:assert(not b.path_cells.has(cell) and not b.blocked_cells.has(cell))
	assert(b.place(Vector2i(7,2),"prism") and b.place(Vector2i(7,5),"prism"))
	var warm:Dictionary=b.tower_at(Vector2i(7,2))
	var cold:Dictionary=b.tower_at(Vector2i(7,5))
	assert(is_equal_approx(b.guardian_interval(warm),1.2*.9))
	assert(is_equal_approx(b.guardian_interval(cold),1.2*1.25))
	var cp=CP.new("user://frostspire-terrain.json")
	assert(cp.save(b,15,"siege"))
	var restored=cp.restore_checkpoint(d,25)
	assert(restored.terrain_intervals==b.terrain_intervals and restored.towers.size()==2)
	assert(is_equal_approx(restored.guardian_interval(restored.towers[0]),b.guardian_interval(warm)))
	assert(cp.discard())
	assert(b.begin_wave());b.queue.clear();b.spawn("shield",1)
	var e:Dictionary=b.enemies[0];e.hp=1000;e.shield=1000;e.progress=10.0;e.freeze=4.0
	b.step(.05)
	assert(is_equal_approx(warm.cooldown,1.08))
	for i in range(15):b.step(.05)
	assert(warm.cooldown<.4)
	print("NATIVE_FROSTSPIRE_TERRAIN PASS real attack interval modifiers, restore, cooldown changes and legacy protection")
	quit()
