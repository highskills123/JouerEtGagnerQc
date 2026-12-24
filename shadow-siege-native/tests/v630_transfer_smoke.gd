extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://v630-transfer-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	scene.campaign=campaign_script.new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	var progress:=FileAccess.get_file_as_string("res://tests/fixtures/v630-campaign.json")
	var formation:=FileAccess.get_file_as_string("res://tests/fixtures/v630-prep.json")
	scene.show_backup();await process_frame;scene.battle_backup_button.pressed.emit();await process_frame
	assert(scene.battle_backup_text.text.is_empty())
	scene.battle_backup_text.text=formation;scene.restore_battle_backup()
	assert("Restore campaign first" in scene.battle_backup_notice.text and not scene.checkpoint.exists())
	scene.show_backup();scene.backup_text.text=progress;scene.restore_backup()
	assert(scene.campaign.total_stars()==74 and scene.campaign.unlocked==25)
	var stable_campaign:String=scene.campaign.export_backup()
	scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=formation;scene.restore_battle_backup()
	assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
	var stable_prep:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
	assert(JSON.parse_string(stable_prep)==JSON.parse_string(formation))
	scene.battle_backup_text.text="invalid";scene.restore_battle_backup()
	assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==stable_prep)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame
	assert(scene.realm_index==1 and scene.battle.hero_id=="yuki" and scene.battle.gold==48 and scene.battle.hero_cell==Vector2(9,7))
	assert(scene.battle.towers.size()==3 and scene.battle.tower_at(Vector2i(7,7)).priority=="boss" and scene.battle.tower_at(Vector2i(3,2)).type=="frost" and scene.battle.tower_at(Vector2i(6,3)).type=="prism")
	assert(scene.battle.hero_skin_id=="frostspire" and scene.battle.guardian_skin_id=="ember")
	assert(scene.field.hero_texture()==scene.hero_portrait("yuki","frostspire") and scene.field.guardian_texture("blade")==scene.guardian_portrait("blade","ember"))
	assert(scene.field.backdrop_path.ends_with("moon-district-painted.webp") and scene.field.guardian_texture("spirit")==scene.guardian_portrait("spirit","ember"))
	assert(scene.battle.difficulty.name=="Siege" and scene.battle.alternate_path.size()==7 and scene.battle.blocked_cells.size()==4)
	assert(scene.battle.begin_wave() and scene.campaign.export_backup()==stable_campaign)
	scene.battle.queue.clear();scene.battle.spawn("scout");scene.battle.spawn("swift")
	assert(scene.battle.point(scene.battle.enemies[0])==scene.battle.path[0] and scene.battle.point(scene.battle.enemies[1])==scene.battle.alternate_path[0])
	assert(scene.checkpoint.export_checkpoint(scene.catalog,25)==stable_prep)
	assert(scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_V630_TRANSFER PASS exact prior campaign and prep restore, no overwrite, real wave start")
	quit()
