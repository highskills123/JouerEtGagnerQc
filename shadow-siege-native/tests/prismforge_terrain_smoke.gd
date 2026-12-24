extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	var b=DATA.new(d,17,"siege")
	assert(b.terrain_shield.size()==4 and DATA.new(d,17,"normal").terrain_shield.is_empty() and DATA.new(d,17,"siege","akira",true).terrain_shield.is_empty())
	for cell in b.terrain_shield:assert(not b.path_cells.has(cell) and not b.blocked_cells.has(cell))
	assert(b.place(Vector2i(6,3),"prism") and b.place(Vector2i(3,4),"prism"))
	var strong:Dictionary=b.tower_at(Vector2i(6,3))
	var weak:Dictionary=b.tower_at(Vector2i(3,4))
	assert(is_equal_approx(b.guardian_shield_multiplier(strong),1.6*1.2))
	assert(is_equal_approx(b.guardian_shield_multiplier(weak),1.6*.8))
	var cp=CP.new("user://prismforge-terrain.json");assert(cp.save(b,17,"siege"))
	assert(cp.restore_checkpoint(d,25).terrain_shield==b.terrain_shield);assert(cp.discard())
	assert(b.begin_wave());b.queue.clear();b.spawn("shield")
	var e:Dictionary=b.enemies[0];e.shield=1000;e.hp=1000
	b.tower_hit(strong,e,17.0);assert(is_equal_approx(e.shield,1000-17.*1.6*1.2) and e.hp==1000)
	e.shield=1000;b.tower_hit(weak,e,17.0);assert(is_equal_approx(e.shield,1000-17.*1.6*.8) and e.hp==1000)
	e.shield=0;b.tower_hit(strong,e,17.0);var after:float=e.hp
	b.tower_hit(weak,e,17.0);assert(is_equal_approx(after-e.hp,17.0))
	print("NATIVE_PRISMFORGE_TERRAIN PASS exact real shield damage boosts/reduction; unshielded HP unchanged and save restore")
	quit()
