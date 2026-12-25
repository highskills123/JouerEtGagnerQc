extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for skin in ["moon","solar"]:
		var path:="user://v800-transfer-%s-%d.json" % [skin,Time.get_ticks_usec()]
		scene.campaign=load("res://scripts/campaign.gd").new(25,path)
		scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
		var progress:=FileAccess.get_file_as_string("res://tests/fixtures/v800-"+skin+"-campaign.json")
		var prep:=FileAccess.get_file_as_string("res://tests/fixtures/v800-"+skin+"-prep.json")
		assert(not scene.checkpoint.exists())
		# Realm zero is already available in a fresh install. Restore the campaign first to retain the actual earned costumes.
		scene.show_backup();scene.backup_text.text=progress;scene.restore_backup()
		assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
		var stable:String=scene.campaign.export_backup()
		scene.battle_backup_button.pressed.emit();await process_frame
		scene.battle_backup_text.text=prep;scene.restore_battle_backup()
		assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
		var snapshot:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
		assert(JSON.parse_string(snapshot)==JSON.parse_string(prep))
		scene.battle_backup_text.text="{}";scene.restore_battle_backup()
		assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		scene.show_menu();scene.home_play.pressed.emit();await process_frame;await process_frame
		var b=scene.battle
		assert(b.hero_id=="akira" and b.hero_skin_id==skin and b.guardian_skin_id=="ember" and b.gold==175 and b.towers.size()==1)
		var t:Dictionary=b.towers[0]
		assert(t.type=="blade" and t.cell==Vector2i(1,1))
		scene.zoom_button.pressed.emit();await process_frame
		assert(scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		scene.launch.pressed.emit()
		var hero_frames:Dictionary={}
		var blade_frames:Dictionary={}
		for i in range(1200):
			b.step(.025)
			var hf:int=b.swing_frame()
			var bf:int=b.blade_frame(t.id)
			if hf>=0:
				hero_frames[hf]=true
				assert(scene.field.hero_attack_texture().resource_path.ends_with("akira-"+skin+"-swing-"+str(hf)+".webp"))
			if bf>=0:
				blade_frames[bf]=true
				assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("blade-ember-swing-"+str(bf)+".webp"))
			if hero_frames.size()==4 and blade_frames.size()==4 and b.kills>=1:break
			if b.phase!="wave":break
		assert(hero_frames.size()==4 and blade_frames.size()==4 and b.kills>=1)
		assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		assert(scene.checkpoint.discard())
		for suffix in ["",".bak",".tmp"]:
			if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
		scene.show_menu();await process_frame
	print("NATIVE_V800_TRANSFER PASS exact original V800 Moonlight and Solar campaign plus Ember Blade preparation, real wave attacks all four poses, no overwrite")
	quit()
