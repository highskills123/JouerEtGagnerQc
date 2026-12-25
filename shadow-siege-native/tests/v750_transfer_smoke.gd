extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://v750-transfer-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	scene.campaign=campaign_script.new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	var progress:=FileAccess.get_file_as_string("res://tests/fixtures/v750-campaign.json")
	var formation:=FileAccess.get_file_as_string("res://tests/fixtures/v750-prep.json")
	scene.show_backup();await process_frame;scene.battle_backup_button.pressed.emit();await process_frame
	assert(scene.battle_backup_text.text.is_empty())
	scene.battle_backup_text.text=formation;scene.restore_battle_backup()
	assert("Restore campaign first" in scene.battle_backup_notice.text and not scene.checkpoint.exists())
	scene.show_backup();scene.backup_text.text=progress;scene.restore_backup()
	assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
	var stable_campaign:String=scene.campaign.export_backup()
	scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=formation;scene.restore_battle_backup()
	assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
	var stable_prep:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
	assert(JSON.parse_string(stable_prep)==JSON.parse_string(formation))
	scene.battle_backup_text.text="invalid";scene.restore_battle_backup()
	assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==stable_prep)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame
	assert(scene.realm_index==24 and scene.battle.hero_id=="akira" and scene.battle.gold==1527 and scene.battle.hero_cell==Vector2(7,4))
	assert(scene.battle.towers.size()==4 and scene.battle.tower_at(Vector2i(2,4)).priority=="support")
	assert(scene.battle.tower_at(Vector2i(6,4)).priority=="shielded" and scene.battle.tower_at(Vector2i(8,4)).type=="blade")
	assert(scene.battle.hero_skin_id=="solar" and scene.battle.guardian_skin_id=="frostspire")
	assert(scene.field.hero_texture()==scene.hero_portrait("akira","solar"))
	assert(scene.field.backdrop_path.ends_with("threefold-citadel-painted.webp") and scene.field.backdrop.get_width()==1920)
	assert(scene.battle.difficulty.name=="Nightmare" and scene.battle.path.size()==33 and scene.battle.alternate_path.is_empty() and scene.battle.map.waves==46)
	assert(scene.field.PAINTED_SPIRIT.get_width()==768 and scene.field.PAINTED_BLADE.get_width()==768 and scene.field.PAINTED_FROST.get_width()==768)
	assert(scene.field.ARROW_PROJECTILE_ART.get_width()==768 and scene.field.WISP_FLOAT[0].get_width()==640)
	assert(scene.battle.begin_wave() and scene.campaign.export_backup()==stable_campaign)
	for k in range(20):
		scene.battle.step(0.05)
		if not scene.battle.enemies.is_empty():break
	assert(not scene.battle.enemies.is_empty() and scene.battle.enemies[0].type=="scout")
	assert(scene.checkpoint.export_checkpoint(scene.catalog,25)==stable_prep)
	assert(scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_V750_TRANSFER PASS exact Threefold Citadel UI campaign/prep, HD terrain, Solar Akira and Nightmare and actual wave start, no overwrite")
	quit()
