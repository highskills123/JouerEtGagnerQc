extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var path:="user://v840-transfer-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	scene.frostspire_journal=load("res://scripts/training.gd").new(path+"-trial")
	scene.show_backup();scene.backup_text.text=FileAccess.get_file_as_string("res://tests/fixtures/v840-frostspire-campaign.json");scene.restore_backup()
	assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
	var stable:String=scene.campaign.export_backup()
	var prep:=FileAccess.get_file_as_string("res://tests/fixtures/v840-frostspire-prep.json")
	scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=prep;scene.restore_battle_backup()
	assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
	var snapshot:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
	assert(JSON.parse_string(snapshot)==JSON.parse_string(prep))
	scene.battle_backup_text.text="{}";scene.restore_battle_backup()
	assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame;await process_frame
	var b=scene.battle;var f=scene.field
	assert(scene.realm_index==15 and b.gold==653 and b.towers.size()==3 and b.towers[1].level==2 and b.towers[2].level==2)
	assert(b.hero_skin_id=="moon" and b.guardian_skin_id=="moon" and b.hero_cell==b.path[1])
	assert(b.guardian_cues.is_empty() and f.realm_shrine_key=="frost" and f.realm_portal_key=="frost")
	assert(not f.has_node("CachedTerrainDisplay") and f.monarch_ward_art==null)
	var foundations:Array[Dictionary]=f.guardian_base_entries(64.0)
	f.update_guardian_base_meshes(foundations)
	assert(f.guardian_base_ring_mesh.visible_instance_count==3)
	scene.launch.pressed.emit()
	var lanes:Dictionary={}
	for i in range(100):
		b.step(.025)
		for e in b.enemies:lanes[e.lane]=true
		if lanes.size()==2:break
	assert(lanes.size()==2)
	var shadows:Array[Rect2]=f.enemy_shadow_entries(64.0)
	assert(shadows.size()>0)
	f.update_enemy_shadow_mesh(shadows);assert(f.enemy_shadow_mesh.visible_instance_count==shadows.size())
	var bars:Array[Dictionary]=[]
	for e in b.enemies:bars.append_array(f.enemy_health_entries(f.center(b.point(e)),64.0,e))
	f.update_enemy_health_mesh(bars);assert(f.enemy_health_mesh.visible_instance_count==bars.size())
	assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	# An actual live training challenge, with legitimate paid game-gold kit.
	scene.show_training_hall();await process_frame
	scene.training_hall_buttons[15].pressed.emit();await process_frame
	b=scene.battle;f=scene.field
	assert(scene.frostspire_trial and b.hero_id=="yuki")
	for cell in [Vector2i(1,3),Vector2i(3,3),Vector2i(3,4),Vector2i(5,4),Vector2i(5,3),Vector2i(5,2)]:
		assert(b.place(cell,"prism"));assert(b.set_priority(cell,"boss"))
	for cell in [Vector2i(1,2),Vector2i(3,1),Vector2i(5,1),Vector2i(7,3),Vector2i(7,4)]:
		assert(b.place(cell,"spirit"));assert(b.set_priority(cell,"boss"))
	assert(b.place(Vector2i(3,6),"frost"))
	scene.launch.pressed.emit()
	assert(f.monarch_ward_art!=null and f.enemy_pose_cache.monarch_charge.size()==4)
	var seen:Dictionary={}
	for i in range(15000):
		b.step(.025)
		for e in b.enemies:
			if e.type=="monarch" and e.crystal_charge>0:
				var pose:int=f.monarch_charge_pose(e)
				seen[pose]=true
				assert(f.monarch_charge_texture(e)==f.enemy_pose_cache.monarch_charge[pose] and f.monarch_ward_texture(e)==f.monarch_ward_art)
		if b.phase!="wave":break
	assert(seen.size()>0 and b.phase=="won" and b.monarchs_defeated==1 and b.crystal_wards_broken>=1)
	assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	print("NATIVE_V840_MONARCH_TRANSFER PASS exact V840 prep, batched actual formation/enemies and genuine training ward poses ",seen.keys())
	quit()
