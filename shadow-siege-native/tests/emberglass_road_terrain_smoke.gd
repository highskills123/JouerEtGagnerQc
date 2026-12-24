extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	var b=DATA.new(d,16,"siege")
	assert(b.path_speed_cells.size()==4 and DATA.new(d,16,"normal").path_speed_cells.is_empty() and DATA.new(d,16,"siege","akira",true).path_speed_cells.is_empty())
	for cell in b.path_speed_cells:assert(b.path_cells.has(cell) and not b.blocked_cells.has(cell))
	var cp=CP.new("user://ember-road-terrain.json");assert(cp.save(b,16,"siege"))
	assert(cp.restore_checkpoint(d,25).path_speed_cells==b.path_speed_cells);assert(cp.discard())
	assert(b.begin_wave());b.queue.clear();b.hero_attack_cd=100;b.spawn("scout",1);b.spawn("scout",1)
	var fast:Dictionary=b.enemies[0];var cool:Dictionary=b.enemies[1]
	fast.progress=2.0;cool.progress=9.0
	assert(b.point(fast)==Vector2(2,0) and b.point(cool)==Vector2(6,3))
	assert(is_equal_approx(b.path_speed_multiplier(fast),1.25) and is_equal_approx(b.path_speed_multiplier(cool),.85))
	var previous_fast:float=fast.progress;var previous_cool:float=cool.progress
	b.step(.1)
	assert(is_equal_approx(fast.progress-previous_fast,float(d.enemies.scout.speed)*float(b.difficulty.speed)*1.25*.1))
	assert(is_equal_approx(cool.progress-previous_cool,float(d.enemies.scout.speed)*float(b.difficulty.speed)*.85*.1))
	fast.freeze=1.0;previous_fast=fast.progress;b.step(.1);assert(fast.progress==previous_fast)
	print("NATIVE_EMBERGLASS_ROAD PASS actual fast and cooling movement, freeze precedence and legacy isolation")
	quit()
