extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var script=load("res://scripts/campaign.gd")
	var base:="user://transfer-%d" % Time.get_ticks_usec()
	var old=script.new(25,base+"-old.json")
	var legacy:Dictionary={"schema":1,"records":{"0":3,"1":2}}
	assert(old.import_backup(JSON.stringify(legacy))=="")
	assert(old.unlocked==3 and old.total_stars()==5 and old.hero_skin=="default")
	assert(old.equip_skin("hero","ember"))
	var exact:String=old.export_backup()
	var fresh=script.new(25,base+"-new.json")
	assert(fresh.import_backup('{"schema":1,"records":{"8":3}}')!="")
	assert(fresh.import_backup('{"schema":1,"records":{"0":1},"cosmetics":{"hero":"royal"}}')!="")
	assert(fresh.records.is_empty())
	assert(fresh.import_backup('{"schema":1,"records":{}}')!="")
	assert(fresh.import_backup(exact)=="")
	assert(fresh.total_stars()==5 and fresh.unlocked==3 and fresh.hero_skin=="ember")
	assert(fresh.import_backup(JSON.stringify(legacy))!="")
	var reloaded=script.new(25,base+"-new.json")
	assert(reloaded.export_backup()==fresh.export_backup())
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.campaign=script.new(25,base+"-ui.json")
	scene.show_backup()
	await process_frame
	scene.backup_text.text=exact
	scene.restore_backup()
	assert(scene.campaign.unlocked==3 and scene.backup_notice.text=="Campaign restored and saved.")
	for file in ["-old.json","-new.json","-ui.json"]:
		for suffix in ["",".bak",".tmp"]:
			var p:String=base+file+suffix
			if FileAccess.file_exists(p):DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("NATIVE_TRANSFER PASS V443 schema, skins, native text restore, corrupt input and no overwrite")
	quit()
