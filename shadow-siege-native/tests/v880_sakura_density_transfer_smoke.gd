extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var path:="user://v880-sakura-density-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	scene.show_backup();scene.backup_text.text=FileAccess.get_file_as_string("res://tests/fixtures/v880-sakura-campaign.json");scene.restore_backup()
	assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
	var stable:String=scene.campaign.export_backup()
	var prep:=FileAccess.get_file_as_string("res://tests/fixtures/v880-sakura-prep.json")
	scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=prep;scene.restore_battle_backup()
	assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
	var snapshot:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
	assert(JSON.parse_string(snapshot)==JSON.parse_string(prep))
	scene.battle_backup_text.text="{}";scene.restore_battle_backup()
	assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame;await process_frame
	var b=scene.battle;var f=scene.field
	assert(scene.realm_index==0 and b.gold==11 and b.towers.size()==3 and b.selected_type=="glacier")
	assert(b.towers[1].type=="glacier" and b.towers[1].priority=="strong")
	assert(b.hero_id=="yuki" and b.hero_skin_id=="moon" and b.guardian_skin_id=="moon" and b.hero_cell==b.path[1])
	assert(f.realm_portal_key=="sakura" and f.realm_shrine_key=="sakura" and f.realm_road_key=="sakura")
	assert(f.backdrop.get_size()==Vector2(1920,1536))
	var cfg:=ConfigFile.new()
	assert(cfg.load(f.backdrop_path+".import")==OK and cfg.get_value("params","compress/mode")==1)
	var prior:String=f.static_cache_signature()
	var higher:Vector2i=f.terrain_cache_pixels_for(Vector2(720,600),1.5,"cinematic")
	assert(higher==Vector2i(1080,900))
	var start_size:Vector2=scene.field_view.size
	scene.roster_toggle_button.pressed.emit();await process_frame;await process_frame;await process_frame
	assert(scene.roster_collapsed and scene.field_view.size.y>start_size.y+70 and f.static_cache_signature()!=prior)
	var entries:Array[Dictionary]=f.static_gate_landmark_entries(64.0)
	assert(entries.size()==2 and entries[0].gate.get_center()==f.center(b.path[0]) and entries[1].gate.get_center()==f.center(b.alternate_path[0]))
	var tower:Dictionary=b.tower_at(Vector2i(1,3))
	f.prepare_guardian_art(tower)
	assert(f.guardian_impact_cache.size()==1 and f.guardian_impact_cache.has("glacier"))
	var poses:Dictionary={0:true};var slash:=false;var lanes:Dictionary={};var cast:=false
	scene.launch.pressed.emit()
	for i in range(1600):
		b.step(.025)
		var pose:int=b.glacier_pose(tower)
		poses[pose]=true
		for e in b.enemies:lanes[e.lane]=true
		for effect in b.attack_fx:
			if effect.kind=="glacier_strike":
				assert(f.glacier_slash_texture(effect)!=null);slash=true
		if poses.size()==4 and not cast and not b.enemies.is_empty() and b.skill_cd<=0:
			if b.cast(Vector2i(b.point(b.enemies[0]).round())):
				assert(f.hero_spell_ring_texture(b.attack_fx[-1])!=null);cast=true
		if lanes.size()==2 and poses.size()==4 and slash and cast:break
		if b.phase!="wave":break
	assert(lanes.size()==2 and poses.size()==4 and slash and cast)
	assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	scene.roster_toggle_button.pressed.emit();await process_frame;await process_frame;await process_frame
	assert(not scene.roster_collapsed and scene.roster_scroll.visible and b.phase=="wave")
	print("NATIVE_V880_SAKURA_DENSITY_TRANSFER PASS exact changed priority UI backup, original compressed dimensions, stable route geometry and real Glacier/Yuki")
	quit()
