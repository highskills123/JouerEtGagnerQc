extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var stable:String=scene.campaign.export_backup()
	var Training=load("res://scripts/training.gd");var Daily=load("res://scripts/daily_record.gd");var Survival=load("res://scripts/survival_record.gd")
	# Generate the export using real record methods but separate fixture
	# paths, leaving actual fresh-install journal paths untouched.
	scene.rift_journal=Training.new("user://fixture-rift.json")
	scene.daily_record=Daily.new("user://fixture-daily.json")
	scene.survival_record=Survival.new("user://fixture-survival.json")
	assert(scene.rift_journal.record_success(15,15) and scene.rift_journal.record_success(12,15))
	assert(scene.daily_record.record_success(20000,28,10,10))
	assert(scene.survival_record.record_wave(42))
	var exported:String=scene.export_mastery()
	assert(not exported.is_empty() and "preserved" in scene.import_mastery(exported))
	scene.rift_journal=Training.new("user://rift-training-v1.json");scene.daily_record=Daily.new();scene.survival_record=Survival.new()
	assert("preserved" in scene.import_mastery("{}") and not FileAccess.file_exists(scene.MASTERY_BASELINE_PATH))
	assert(scene.import_mastery(exported).is_empty())
	assert(scene.rift_journal.clears==2 and scene.rift_journal.perfect==1 and scene.daily_record.perfect(20000) and scene.survival_record.best==42)
	assert(not FileAccess.file_exists(scene.rift_journal.file_path) and not FileAccess.file_exists(scene.daily_record.file_path))
	var persisted:=FileAccess.get_file_as_string(scene.MASTERY_BASELINE_PATH)
	assert(not persisted.is_empty() and "preserved" in scene.import_mastery(exported))
	assert(scene.rift_journal.record_success(15,15) and scene.survival_record.record_wave(43))
	assert(scene.campaign.export_backup()==stable)
	scene.queue_free();await process_frame
	var fresh=load("res://main.tscn").instantiate();root.add_child(fresh);await process_frame
	assert(fresh.rift_journal.clears==3 and fresh.rift_journal.perfect==2 and fresh.survival_record.best==43)
	assert(fresh.daily_record.perfect(20000) and fresh.daily_record.streak(20000)==1)
	assert(FileAccess.get_file_as_string(fresh.MASTERY_BASELINE_PATH)==persisted)
	assert(fresh.campaign.export_backup()==stable and fresh.checkpoint.export_checkpoint(fresh.catalog,25).is_empty())
	var f=FileAccess.open(fresh.rift_journal.file_path,FileAccess.WRITE);f.store_string("corrupt-existing");f.close()
	fresh.queue_free();await process_frame
	var last=load("res://main.tscn").instantiate();root.add_child(last);await process_frame
	assert(not last.rift_journal.warning.is_empty() and last.rift_journal.clears==0 and last.export_mastery().is_empty())
	assert(FileAccess.get_file_as_string(last.rift_journal.file_path)=="corrupt-existing" and "preserved" in last.import_mastery(exported))
	print("NATIVE_MASTERY_BASELINE_IMPORT PASS one atomic fresh-install baseline, durable later journal advancement, no overwrite or corrupt recovery guessing, independent campaign and checkpoint")
	quit()
