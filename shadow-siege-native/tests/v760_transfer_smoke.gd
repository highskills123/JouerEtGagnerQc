extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://v760-transfer-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	scene.campaign=campaign_script.new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	var progress:=FileAccess.get_file_as_string("res://tests/fixtures/v760-campaign.json")
	var formation:=FileAccess.get_file_as_string("res://tests/fixtures/v760-prep.json")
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
	assert(scene.realm_index==24 and scene.battle.hero_id=="ren" and scene.battle.gold==2368 and scene.battle.hero_cell==Vector2(7,4))
	assert(scene.battle.towers.size()==4 and scene.battle.tower_at(Vector2i(8,5)).priority=="shielded")
	assert(scene.battle.tower_at(Vector2i(9,1)).type=="spirit" and scene.battle.tower_at(Vector2i(4,2)).type=="frost")
	assert(scene.battle.hero_skin_id=="moon" and scene.battle.guardian_skin_id=="lotus")
	assert(scene.field.hero_texture()==scene.hero_portrait("ren","moon"))
	assert(scene.field.backdrop_path.ends_with("threefold-citadel-painted.webp") and scene.field.backdrop.get_width()==1920)
	assert(scene.battle.difficulty.name=="Siege" and scene.battle.path.size()==33 and scene.battle.alternate_path.is_empty())
	assert(scene.battle.checkpoint_layout_marker=="single" and scene.field.gate_badges().is_empty())
	var fresh=scene.DATA.new(scene.catalog,24,"siege","ren")
	assert(fresh.checkpoint_layout_marker=="dual" and fresh.alternate_path.has(Vector2(8,5)) and fresh.blocked_cells.has(Vector2i(9,1)))
	assert(scene.battle.begin_wave() and scene.campaign.export_backup()==stable_campaign)
	for k in range(20):
		scene.battle.step(0.05)
		if not scene.battle.enemies.is_empty():break
	assert(not scene.battle.enemies.is_empty() and scene.battle.enemies[0].lane==0)
	assert(scene.checkpoint.export_checkpoint(scene.catalog,25)==stable_prep)
	assert(scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_V760_TRANSFER PASS exact V760 Threefold single-lane Siege preparation preserved despite new dual layout and actual wave start, no overwrite")
	quit()
