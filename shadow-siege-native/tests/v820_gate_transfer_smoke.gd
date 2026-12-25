extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var campaign_text:=FileAccess.get_file_as_string("res://tests/fixtures/v820-gates-campaign.json")
	for type in ["frost","ember"]:
		var realm:int=3 if type=="frost" else 16
		var path:="user://v820-%s-gate-%d.json" % [type,Time.get_ticks_usec()]
		scene.campaign=load("res://scripts/campaign.gd").new(25,path)
		scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
		scene.show_backup();scene.backup_text.text=campaign_text;scene.restore_backup()
		assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
		var stable:String=scene.campaign.export_backup()
		var prep:=FileAccess.get_file_as_string("res://tests/fixtures/v820-%s-gate-prep.json" % type)
		scene.battle_backup_button.pressed.emit();await process_frame
		scene.battle_backup_text.text=prep;scene.restore_battle_backup()
		assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
		var snapshot:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
		assert(JSON.parse_string(snapshot)==JSON.parse_string(prep))
		scene.battle_backup_text.text="{}";scene.restore_battle_backup()
		assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		scene.show_menu();scene.home_play.pressed.emit();await process_frame;await process_frame
		var b=scene.battle
		var f=scene.field
		assert(scene.realm_index==realm and b.phase=="build" and b.hero_skin_id=="moon" and b.guardian_skin_id=="moon")
		assert(b.towers.size()==2 and b.towers[0].type=="spirit" and b.towers[1].type=="blade")
		assert(b.gold==(271 if realm==3 else 953))
		assert(b.hero_cell==b.path[1] and f.realm_portal_key==type and f.gate_badges().size()==2)
		assert(f.realm_portal_art.resource_path=="res://assets/%s-portal-landmark-hd.webp" % type)
		assert(scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		scene.zoom_button.pressed.emit();await process_frame;await process_frame
		scene.launch.pressed.emit()
		var gates:Dictionary={}
		var projectile_seen:=false
		var impact_seen:=false
		for i in range(1000):
			b.step(0.025)
			for e in b.enemies:gates[e.lane]=true
			for arrow in b.arrows:
				if f.arrow_projectile_texture(arrow.source)==f.MOON_ARROW_ART:projectile_seen=true
			if b.attack_fx.any(func(fx):return fx.kind=="arrow_impact" and fx.color==Color("#b6dfff")):impact_seen=true
			if gates.size()==2 and projectile_seen and impact_seen:break
			if b.phase!="wave":break
		assert(gates.size()==2 and projectile_seen and impact_seen)
		assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		assert(scene.checkpoint.discard())
		for suffix in ["",".bak",".tmp"]:
			if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
		print("NATIVE_V820_GATE_TRANSFER ",type," actual dual lanes, matching lunar arrow and original backup")
	print("NATIVE_V820_GATE_TRANSFER PASS both exact original V820 UI preparations and earned costumes")
	quit()
