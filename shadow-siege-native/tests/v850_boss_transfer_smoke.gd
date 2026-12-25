extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var path:="user://v850-transfer-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	scene.emberglass_journal=load("res://scripts/training.gd").new(path+"-ember")
	scene.sphinx_journal=load("res://scripts/training.gd").new(path+"-sphinx")
	scene.show_backup();scene.backup_text.text=FileAccess.get_file_as_string("res://tests/fixtures/v850-frostspire-campaign.json");scene.restore_backup()
	assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
	var stable:String=scene.campaign.export_backup()
	var prep:=FileAccess.get_file_as_string("res://tests/fixtures/v850-frostspire-prep.json")
	scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=prep;scene.restore_battle_backup()
	assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
	var snapshot:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
	assert(JSON.parse_string(snapshot)==JSON.parse_string(prep))
	scene.battle_backup_text.text="{}";scene.restore_battle_backup()
	assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame;await process_frame
	var b=scene.battle;var f=scene.field
	assert(scene.realm_index==15 and b.gold==423 and b.towers.size()==4 and b.towers[2].level==3 and b.towers[3].type=="spirit")
	assert(b.hero_skin_id=="moon" and b.guardian_skin_id=="moon" and b.hero_cell==b.path[1])
	assert(f.static_cache_signature(0)!=f.static_cache_signature(1) and f.active_spell_ring_count()==2)
	scene.launch.pressed.emit()
	var cast:=false
	for i in range(160):
		b.step(.025)
		if not b.enemies.is_empty() and b.skill_cd<=0:
			var target:=Vector2i(b.point(b.enemies[0]).round())
			if b.cast(target):
				assert(f.hero_spell_ring_texture(b.attack_fx[-1])!=null)
				cast=true;break
	assert(cast and scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	# The next milestone's exact legitimate training kit was chosen
	# from real simulation, not from forcing an enemy into its charge.
	for kind in ["dragon","sphinx"]:
		scene.show_training_hall();await process_frame
		scene.training_hall_buttons[16 if kind=="dragon" else 29].pressed.emit();await process_frame
		b=scene.battle;f=scene.field
		if kind=="dragon":
			assert(b.sell(Vector2i(2,4)) and b.sell(Vector2i(2,5)))
			for cell in [Vector2i(2,4),Vector2i(2,5),Vector2i(5,2)]:assert(b.place(cell,"spirit"))
		else:
			assert(b.sell(Vector2i(2,2)))
			for cell in [Vector2i(2,4),Vector2i(2,2),Vector2i(4,4)]:assert(b.place(cell,"spirit"))
		scene.launch.pressed.emit()
		var poses:Dictionary={};var result_seen:=false
		for i in range(20000):
			b.step(.025)
			for e in b.enemies:
				if kind=="dragon" and e.type=="rimedragon" and e.dragon_charge>0:
					var pose:int=f.dragon_charge_pose(e)
					poses[pose]=true;assert(f.dragon_charge_texture(e)==f.enemy_pose_cache.dragon_charge[pose])
				if kind=="sphinx" and e.type=="sphinx" and e.sphinx_charge>0:
					var pose:int=f.sphinx_charge_pose(e)
					poses[pose]=true;assert(f.sphinx_charge_texture(e)==f.enemy_pose_cache.sphinx_charge[pose])
			for fx in b.attack_fx:
				if kind=="dragon" and fx.kind=="dragon_breath":
					assert(f.dragon_breath_texture(fx)!=null);result_seen=true
				if kind=="sphinx" and fx.kind=="sphinx_ward_raise":
					assert(fx.shield_gain>=0);result_seen=true
			if b.phase!="wave":break
		assert(poses.size()==4 and result_seen and b.phase=="won" and b.lives==15)
		assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		print("NATIVE_V850_BOSS_TRANSFER ",kind," actual four poses and release, perfect shrine from legitimate training kit")
	print("NATIVE_V850_BOSS_TRANSFER PASS exact restored formation and actual real boss training")
	quit()
