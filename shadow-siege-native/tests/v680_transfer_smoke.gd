extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://v680-transfer-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	scene.campaign=campaign_script.new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	var progress:=FileAccess.get_file_as_string("res://tests/fixtures/v680-campaign.json")
	var formation:=FileAccess.get_file_as_string("res://tests/fixtures/v680-prep.json")
	scene.show_backup();await process_frame;scene.battle_backup_button.pressed.emit();await process_frame
	assert(scene.battle_backup_text.text.is_empty())
	scene.battle_backup_text.text=formation;scene.restore_battle_backup()
	assert("Restore campaign first" in scene.battle_backup_notice.text and not scene.checkpoint.exists())
	scene.show_backup();scene.backup_text.text=progress;scene.restore_backup()
	assert(scene.campaign.total_stars()==69 and scene.campaign.unlocked==25)
	var stable_campaign:String=scene.campaign.export_backup()
	scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=formation;scene.restore_battle_backup()
	assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
	var stable_prep:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
	assert(JSON.parse_string(stable_prep)==JSON.parse_string(formation))
	scene.battle_backup_text.text="invalid";scene.restore_battle_backup()
	assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==stable_prep)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame
	assert(scene.realm_index==16 and scene.battle.hero_id=="akira" and scene.battle.gold==663 and scene.battle.hero_cell==Vector2(0,0))
	assert(scene.battle.towers.size()==4 and scene.battle.tower_at(Vector2i(9,1)).priority=="boss" and scene.battle.tower_at(Vector2i(5,3)).type=="frost" and scene.battle.tower_at(Vector2i(8,1)).type=="nova")
	assert(scene.battle.hero_skin_id=="ember" and scene.battle.guardian_skin_id=="frostspire")
	assert(scene.field.hero_texture()==scene.hero_portrait("akira","ember") and scene.field.guardian_texture("blade")==scene.guardian_portrait("blade","frostspire"))
	assert(scene.field.backdrop_path.ends_with("emberglass-palace-painted.webp") and scene.field.guardian_texture("spirit")==scene.guardian_portrait("spirit","frostspire"))
	assert(scene.battle.difficulty.name=="Siege" and scene.battle.alternate_path.size()==14 and scene.battle.blocked_cells.size()==6)
	assert(scene.battle.checkpoint_layout_marker=="dual" and scene.battle.path_speed_cells.size()==4)
	assert(is_equal_approx(scene.battle.guardian_range(scene.battle.tower_at(Vector2i(5,2))),2.65))
	assert(is_equal_approx(scene.battle.guardian_range(scene.battle.tower_at(Vector2i(5,3))),2.1))
	assert(scene.battle.begin_wave() and scene.campaign.export_backup()==stable_campaign)
	scene.battle.queue.clear();scene.battle.spawn("scout");scene.battle.spawn("swift")
	assert(scene.battle.point(scene.battle.enemies[0])==scene.battle.path[0] and scene.battle.point(scene.battle.enemies[1])==scene.battle.alternate_path[0])
	assert(scene.checkpoint.export_checkpoint(scene.catalog,25)==stable_prep)
	assert(scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_V680_TRANSFER PASS exact prior Emberglass campaign/prep, dual marker, skins and actual path-speed terrain, real wave start and no overwrite")
	quit()
