extends SceneTree
func _initialize()->void:
	var s=load("res://scripts/campaign.gd")
	var path:="user://skin-tier-%d.json" % Time.get_ticks_usec()
	var c=s.new(25,path)
	for i in range(7):assert(c.record_win(i,15,15))
	assert(not c.equip_skin("hero","frostspire"))
	assert(c.record_win(7,15,15) and c.equip_skin("hero","frostspire"))
	assert(not c.equip_skin("guardian","solar"))
	for i in range(8,12):assert(c.record_win(i,15,15))
	assert(c.equip_skin("guardian","solar"))
	var copy=s.new(25,path)
	assert(copy.hero_skin=="frostspire" and copy.guardian_skin=="solar")
	var export:String=copy.export_backup()
	var fresh=s.new(25,path+"-restore")
	assert(fresh.import_backup(export)=="" and fresh.hero_skin=="frostspire" and fresh.guardian_skin=="solar")
	for f in [path,path+"-restore"]:
		for suffix in ["",".bak",".tmp"]:
			if FileAccess.file_exists(f+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(f+suffix))
	print("NATIVE_SKIN_TIERS PASS 24/36 star unlocks, no purchase, reload and transfer")
	quit()
