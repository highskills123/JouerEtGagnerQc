extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://v780-transfer-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	scene.campaign=campaign_script.new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	var progress:=FileAccess.get_file_as_string("res://tests/fixtures/v780-campaign.json")
	var formation:=FileAccess.get_file_as_string("res://tests/fixtures/v780-prep.json")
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
	assert(scene.realm_index==23 and scene.battle.hero_id=="aiko" and scene.battle.gold==1880 and scene.battle.hero_cell==Vector2(8,4))
	assert(scene.battle.towers.size()==4 and scene.battle.tower_at(Vector2i(1,1)).priority=="support")
	assert(scene.battle.tower_at(Vector2i(2,2)).type=="thunder" and scene.battle.tower_at(Vector2i(4,2)).type=="tide")
	assert(scene.battle.hero_skin_id=="moon" and scene.battle.guardian_skin_id=="lotus")
	assert(scene.field.hero_texture()==scene.hero_portrait("aiko","moon") and scene.field.hero_texture().get_width()==768)
	assert(scene.field.backdrop_path.ends_with("opal-cathedral-painted.webp") and scene.field.backdrop.get_width()==1920)
	assert(scene.battle.difficulty.name=="Siege" and scene.battle.path.size()==scene.DATA.new(scene.catalog,23,"siege","aiko").path.size() and scene.battle.alternate_path.size()==14)
	assert(scene.battle.checkpoint_layout_marker=="dual" and not scene.field.gate_badges().is_empty())
	assert(scene.battle.begin_wave() and scene.campaign.export_backup()==stable_campaign)
	var lanes:Dictionary={}
	var kinds:Dictionary={}
	for k in range(250):
		scene.battle.step(0.05)
		for e in scene.battle.enemies:lanes[e.lane]=true
		for fx in scene.battle.attack_fx:kinds[fx.kind]=true
		if lanes.size()==2 and kinds.has("etcher_mark") and kinds.has("tide_pulse") and kinds.has("thunder_cast"):break
	assert(lanes.has(0) and lanes.has(1) and kinds.has("etcher_mark") and kinds.has("tide_pulse") and kinds.has("thunder_cast"))
	assert(scene.checkpoint.export_checkpoint(scene.catalog,25)==stable_prep)
	assert(scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_V780_TRANSFER PASS exact V780 Opal dual Siege formation, Aiko, three actual animated tower casts and both lanes, no overwrite")
	quit()
