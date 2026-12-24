extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://v650-transfer-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	scene.campaign=campaign_script.new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	var progress:=FileAccess.get_file_as_string("res://tests/fixtures/v650-campaign.json")
	var formation:=FileAccess.get_file_as_string("res://tests/fixtures/v650-prep.json")
	scene.show_backup();await process_frame;scene.battle_backup_button.pressed.emit();await process_frame
	assert(scene.battle_backup_text.text.is_empty())
	scene.battle_backup_text.text=formation;scene.restore_battle_backup()
	assert("Restore campaign first" in scene.battle_backup_notice.text and not scene.checkpoint.exists())
	scene.show_backup();scene.backup_text.text=progress;scene.restore_backup()
	assert(scene.campaign.total_stars()==72 and scene.campaign.unlocked==25)
	var stable_campaign:String=scene.campaign.export_backup()
	scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=formation;scene.restore_battle_backup()
	assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
	var stable_prep:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
	assert(JSON.parse_string(stable_prep)==JSON.parse_string(formation))
	scene.battle_backup_text.text="invalid";scene.restore_battle_backup()
	assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==stable_prep)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame
	assert(scene.realm_index==8 and scene.battle.hero_id=="yuki" and scene.battle.gold==237 and scene.battle.hero_cell==Vector2(0,7))
	assert(scene.battle.towers.size()==4 and scene.battle.tower_at(Vector2i(8,3)).priority=="boss" and scene.battle.tower_at(Vector2i(6,5)).type=="frost" and scene.battle.tower_at(Vector2i(6,6)).type=="flame")
	assert(scene.battle.hero_skin_id=="moon" and scene.battle.guardian_skin_id=="lotus")
	assert(scene.field.hero_texture()==scene.hero_portrait("yuki","moon") and scene.field.guardian_texture("blade")==scene.guardian_portrait("blade","lotus"))
	assert(scene.field.backdrop_path.ends_with("jade-labyrinth-painted.webp") and scene.field.guardian_texture("spirit")==scene.guardian_portrait("spirit","lotus"))
	assert(scene.battle.difficulty.name=="Siege" and scene.battle.alternate_path.size()==14 and scene.battle.blocked_cells.size()==5)
	assert(scene.battle.begin_wave() and scene.campaign.export_backup()==stable_campaign)
	scene.battle.queue.clear();scene.battle.spawn("scout");scene.battle.spawn("swift")
	assert(scene.battle.point(scene.battle.enemies[0])==scene.battle.path[0] and scene.battle.point(scene.battle.enemies[1])==scene.battle.alternate_path[0])
	assert(scene.checkpoint.export_checkpoint(scene.catalog,25)==stable_prep)
	assert(scene.checkpoint.discard())
	# The exact V650 Crystal export predates the second path. A legal
	# blade at (1,6) is now on an obstacle in the authored variant.
	var older:=FileAccess.get_file_as_string("res://tests/fixtures/v650-crystal-single-prep.json")
	assert(scene.checkpoint.import_checkpoint(older,scene.catalog,25).is_empty())
	var legacy=scene.checkpoint.restore_checkpoint(scene.catalog,25)
	assert(legacy.alternate_path.is_empty() and legacy.terrain_ranges.is_empty() and legacy.gold==568)
	assert(legacy.tower_at(Vector2i(1,6)).priority=="boss" and legacy.tower_at(Vector2i(4,4)).type=="frost")
	assert(legacy.checkpoint_layout_marker=="single" and scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_V650_TRANSFER PASS exact prior campaign and Jade prep restore, legacy Crystal formation retained, no overwrite")
	quit()
