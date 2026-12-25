extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://v790-transfer-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	var progress:=FileAccess.get_file_as_string("res://tests/fixtures/v790-campaign.json")
	var scarab_prep:=FileAccess.get_file_as_string("res://tests/fixtures/v790-prep.json")
	var binder_prep:=FileAccess.get_file_as_string("res://tests/fixtures/v790-binder-prep.json")
	scene.show_backup();await process_frame;scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=scarab_prep;scene.restore_battle_backup()
	assert("Restore campaign first" in scene.battle_backup_notice.text and not scene.checkpoint.exists())
	scene.show_backup();scene.backup_text.text=progress;scene.restore_backup()
	assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
	var stable:String=scene.campaign.export_backup()
	for i in range(2):
		var formation:String=scarab_prep if i==0 else binder_prep
		var desired_wave:int=5 if i==0 else 7
		var species:String="scarab" if i==0 else "binder"
		scene.show_backup();scene.battle_backup_button.pressed.emit();await process_frame
		scene.battle_backup_text.text=formation;scene.restore_battle_backup()
		assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
		var snapshot:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
		assert(JSON.parse_string(snapshot)==JSON.parse_string(formation))
		scene.battle_backup_text.text="{}";scene.restore_battle_backup()
		assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		scene.show_menu();scene.home_play.pressed.emit();await process_frame;await process_frame
		var b=scene.battle
		assert(scene.realm_index==18 and b.wave==desired_wave and b.lives==15 and b.hero_id=="akira")
		assert(b.hero_skin_id=="ember" and b.guardian_skin_id=="moon" and b.selected_type=="frost")
		assert(b.gold==(429 if i==0 else 735) and scene.field.backdrop.get_width()==1920)
		scene.zoom_button.pressed.emit();await process_frame
		assert(scene.field.camera_zoom==1.35 and scene.battle_overview.visible)
		assert(scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		assert(b.begin_wave())
		var found:bool=false
		var chain:bool=false
		for tick in range(2500):
			b.step(0.05)
			for e in b.enemies:
				if e.type==species:
					found=true
					assert(scene.field.enemy_walk_texture(e).get_width()==640)
					if species=="binder":
						for t in b.towers:
							if b.binder_source(t)==e:chain=true
			if found and (i==0 or chain):break
			if b.phase!="wave":break
		assert(found and (i==0 or chain))
		assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		assert(scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_V790_TRANSFER PASS exact V790 Dawnwatch waves 6 and 8, both painted creatures and actual binding, camera has no save effect")
	quit()
