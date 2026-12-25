extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var path:="user://v860-ocean-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	scene.sphinx_journal=load("res://scripts/training.gd").new(path+"-sphinx")
	scene.show_backup();scene.backup_text.text=FileAccess.get_file_as_string("res://tests/fixtures/v860-ocean-campaign.json");scene.restore_backup()
	assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
	var stable:String=scene.campaign.export_backup()
	var prep:=FileAccess.get_file_as_string("res://tests/fixtures/v860-ocean-prep.json")
	scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=prep;scene.restore_battle_backup()
	assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
	var snapshot:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
	assert(JSON.parse_string(snapshot)==JSON.parse_string(prep))
	scene.battle_backup_text.text="{}";scene.restore_battle_backup()
	assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame;await process_frame
	var b=scene.battle;var f=scene.field
	assert(scene.realm_index==21 and b.gold==1014 and b.towers.size()==4 and b.towers[0].level==2 and b.towers[1].priority=="strong")
	assert(b.hero_id=="mira" and b.hero_skin_id=="moon" and b.guardian_skin_id=="moon" and b.hero_cell==b.path[1])
	assert(f.realm_portal_key=="tide" and f.realm_shrine_key=="tide" and f.realm_road_key=="tide")
	scene.launch.pressed.emit()
	var lanes:Dictionary={};var painted:Dictionary={};var cast:=false
	for i in range(1400):
		b.step(.025)
		for e in b.enemies:lanes[e.lane]=true
		for effect in b.attack_fx:
			if effect.kind=="tide_pulse":
				assert(f.tide_pulse_art_texture(effect)!=null);painted.tide=true
			elif effect.kind=="etcher_mark":
				assert(f.etcher_mark_texture(effect)!=null);painted.etcher=true
		if not cast and not b.enemies.is_empty() and b.skill_cd<=0:
			if b.cast(Vector2i(b.point(b.enemies[0]).round())):
				assert(f.hero_spell_ring_texture(b.attack_fx[-1])!=null);cast=true
		if lanes.size()==2 and painted.size()==2 and cast:break
		if b.phase!="wave":break
	assert(lanes.size()==2 and painted.size()==2 and cast)
	assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	# Genuine Sphinx trial: the exact source-proven V860 kit wins without
	# injected damage and exposes the actual boss defeat ghost.
	scene.show_training_hall();await process_frame
	scene.training_hall_buttons[29].pressed.emit();await process_frame
	b=scene.battle;f=scene.field
	assert(b.sell(Vector2i(2,2)))
	for cell in [Vector2i(2,4),Vector2i(2,2),Vector2i(4,4)]:assert(b.place(cell,"spirit"))
	scene.launch.pressed.emit()
	var seen:=false
	for i in range(20000):
		b.step(.025)
		for ghost in b.defeat_fx:
			if ghost.boss and ghost.type=="sphinx":
				seen=true
				var at:Vector2=f.center(ghost.position)
				assert(f.boss_defeat_shockwave_rect(at,64.0,f.defeat_opacity(ghost)).get_center().is_equal_approx(at))
				assert(f.BOSS_DEFEAT_SHOCKWAVE.get_width()==768)
		if b.phase!="wave":break
	assert(seen and b.phase=="won" and b.lives==15)
	assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	print("NATIVE_V860_OCEAN_TRANSFER PASS real V860 restored ocean formation, both lanes, Tide/Etcher/Mira effects and actual Sphinx defeat")
	quit()
