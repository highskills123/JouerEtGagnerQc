extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	# In V640 Ashen was still a single-lane Siege map. Its previously
	# legal (1,1) tower would overlap a new blocked tile in V650.
	var legacy=DATA.new(d,7,"siege","akira",true)
	assert(legacy.alternate_path.is_empty() and legacy.place(Vector2i(1,1),"blade"))
	var cp=CP.new("user://layout-migration.json")
	var raw=cp.capture(legacy,7,"siege");raw.erase("siege_layout")
	assert(cp.import_checkpoint(JSON.stringify(raw),d,25).is_empty())
	var restored=cp.restore_checkpoint(d,25)
	assert(restored.alternate_path.is_empty() and restored.tower_at(Vector2i(1,1)).type=="blade")
	assert(restored.checkpoint_layout_marker=="single" and restored.gold==legacy.gold)
	assert(JSON.parse_string(cp.export_checkpoint(d,25)).siege_layout=="single")
	assert(cp.save(restored,7,"siege") and cp.discard())
	var modern=DATA.new(d,7,"siege")
	assert(modern.checkpoint_layout_marker=="dual" and not modern.place(Vector2i(1,1),"blade"))
	assert(modern.place(Vector2i(3,3),"blade"))
	var modern_raw=cp.capture(modern,7,"siege")
	assert(modern_raw.siege_layout=="dual")
	modern_raw.towers[0].cell=[1,1]
	assert(cp.decode(modern_raw,d,25)==null)
	raw.towers[0].cell=[2,2] # Actually on original primary road: always invalid.
	assert(cp.decode(raw,d,25)==null)
	assert(restored.begin_wave());restored.queue.clear();restored.spawn("scout");restored.spawn("swift")
	assert(restored.enemies[0].lane==0 and restored.enemies[1].lane==0)
	print("NATIVE_SIEGE_LAYOUT_MIGRATION PASS conflicting old save keeps legal old geometry; explicit new dual save rejects invalid tile")
	quit()
