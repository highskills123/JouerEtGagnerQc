extends SceneTree
const PACK=preload("res://scripts/mastery_backup.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var trials:Array=scene.training_catalog().map(func(row):return int(row[0]))
	var daily:Array=scene.daily_rotation_catalog().map(func(row):return int(row[0]))
	var stable:String=scene.campaign.export_backup()
	var empty:=PACK.snapshot(scene.training_catalog(),scene.daily_record,scene.survival_record)
	assert(PACK.decode(JSON.stringify(empty),trials,daily)==empty and not PACK.has_progress(empty))
	assert(scene.rift_journal.record_success(12,15))
	assert(scene.daily_record.record_success(20000,28,10,10))
	assert(scene.survival_record.record_wave(34))
	var real:=PACK.snapshot(scene.training_catalog(),scene.daily_record,scene.survival_record)
	var text:=JSON.stringify(real);var checked:=PACK.decode(text,trials,daily)
	assert(checked==real and PACK.has_progress(checked) and checked.trials["31"].clears==1 and checked.survival==34)
	for type in ["invalid","unknown_trial","unknown_day","perfect_exceeds","wrong_perfect","oversized","foreign_data"]:
		var copy:Dictionary=real.duplicate(true)
		match type:
			"invalid":copy.survival=201
			"unknown_trial":copy.trials["99"]={"clears":1,"perfect":1}
			"unknown_day":copy.days["20"]={"trial":31,"perfect":true}
			"perfect_exceeds":copy.trials["31"].perfect=2
			"wrong_perfect":copy.days["20000"].perfect=1
			"oversized":copy.trials["31"].clears=1000001
			"foreign_data":copy["wallet"]="not part of local mastery"
		assert(PACK.decode(JSON.stringify(copy),trials,daily).is_empty(),type)
	assert(PACK.decode("{}",trials,daily).is_empty() and PACK.decode(" ".repeat(PACK.MAX_BYTES+1),trials,daily).is_empty())
	assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25).is_empty())
	print("NATIVE_MASTERY_PACK_VALIDATION PASS bounded separate offline training/daily/survival snapshot, exact local data and strict corruption/schema rejection")
	quit()
