extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var base:="user://v480-transfer-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	var exact:=FileAccess.get_file_as_string("res://tests/fixtures/v480-campaign.json")
	scene.campaign=campaign_script.new(25,base)
	scene.show_backup();await process_frame
	scene.backup_text.text=exact;scene.restore_backup()
	assert(scene.backup_notice.text=="Campaign restored and saved.")
	assert(scene.campaign.total_stars()==35 and scene.campaign.unlocked==15)
	assert(scene.campaign.hero_skin=="lotus" and scene.campaign.guardian_skin=="royal")
	assert(scene.campaign.skin_available("frostspire") and not scene.campaign.skin_available("solar"))
	var stable:String=scene.campaign.export_backup()
	scene.backup_text.text='{"schema":1,"records":{"0":1}}'
	scene.restore_backup()
	assert("Existing campaign preserved" in scene.backup_notice.text and scene.campaign.export_backup()==stable)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame
	assert(scene.realm_index==14 and scene.battle.hero_tint==scene.campaign.skin_color("lotus") and scene.battle.guardian_tint==scene.campaign.skin_color("royal"))
	assert(scene.battle.hero_skin_id=="lotus" and scene.battle.guardian_skin_id=="royal")
	assert(campaign_script.new(25,base).export_backup()==stable)
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(base+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(base+suffix))
	print("NATIVE_V480_TRANSFER PASS exact V480 fixture, 35 stars, 2 equipped skins, live realm 15, refuse overwrite")
	quit()
