extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	for kind in ["default","moon","yuki"]:
		var path:="user://v890-movement-%s-%d.json" % [kind,Time.get_ticks_usec()]
		scene.campaign=load("res://scripts/campaign.gd").new(25,path)
		scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
		scene.show_menu();scene.show_backup();scene.backup_text.text=FileAccess.get_file_as_string("res://tests/fixtures/v890-movement-%s-campaign.json" % kind);scene.restore_backup()
		assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
		var stable:String=scene.campaign.export_backup()
		var prep:=FileAccess.get_file_as_string("res://tests/fixtures/v890-movement-%s-prep.json" % kind)
		scene.battle_backup_button.pressed.emit();await process_frame
		scene.battle_backup_text.text=prep;scene.restore_battle_backup()
		assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
		var snapshot:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
		assert(JSON.parse_string(snapshot)==JSON.parse_string(prep))
		scene.battle_backup_text.text="{}";scene.restore_battle_backup()
		assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		scene.show_menu();await process_frame
		assert(scene.home_logo.texture.resource_path.ends_with("shadow-siege-wordmark.webp"))
		scene.home_play.pressed.emit();await process_frame;await process_frame
		var b=scene.battle;var f=scene.field
		assert(scene.realm_index==0 and b.gold==31 and b.towers.size()==3)
		assert(b.hero_id==("yuki" if kind=="yuki" else "akira") and b.hero_skin_id==("default" if kind=="default" else "moon"))
		assert(f.hero_relocation_frames.is_empty() and f.hero_relocation_pose()==-1)
		scene.launch.pressed.emit();assert(b.phase=="wave")
		var origin:Vector2=b.hero_cell
		var target:=Vector2i(b.path[b.path.size()-3])
		var before_fx:int=b.attack_fx.size()
		scene.move_button.pressed.emit();scene._tile(target)
		assert(b.hero_cell==Vector2(target) and b.hero_relocation_fx.origin==origin)
		assert(b.attack_fx.size()==before_fx and b.kills==0)
		var poses:Dictionary={}
		for i in range(20):
			var pose:int=f.hero_relocation_pose()
			if pose>=0:
				poses[pose]=true
				var art:Texture2D=f.hero_relocation_texture()
				var prefix:String="yuki-relocate" if kind=="yuki" else ("akira-moon-relocate" if kind=="moon" else "akira-relocate")
				assert(art.resource_path.ends_with("%s-%d.webp" % [prefix,pose]))
			b.step(scene.COMBAT_TICK)
			if b.hero_relocation_fx.is_empty():break
		assert(poses.size()==4 and b.hero_relocation_fx.is_empty() and b.hero_cell==Vector2(target))
		assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		print("NATIVE_V890_MOVEMENT_TRANSFER ",kind," exact actual UI export, real legal wave relocation, four correct frames")
	print("NATIVE_V890_MOVEMENT_TRANSFER PASS three exact earned preparations, no overwrite, original home art and genuine movement frames")
	quit()
