extends SceneTree
func _initialize()->void:call_deferred("run")
func free_pad(b)->Vector2i:
	for y in range(8):
		for x in range(10):
			var cell:=Vector2i(x,y)
			if not b.path_cells.has(cell) and not b.blocked_cells.has(cell) and b.tower_at(cell).is_empty():return cell
	return Vector2i(-1,-1)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var campaign_text:=FileAccess.get_file_as_string("res://tests/fixtures/v830-sanctuaries-campaign.json")
	for type in ["ashen","frostspire"]:
		var realm:int=7 if type=="ashen" else 15
		var theme:String="ember" if realm==7 else "frost"
		var path:="user://v830-%s-%d.json" % [type,Time.get_ticks_usec()]
		scene.campaign=load("res://scripts/campaign.gd").new(25,path)
		scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
		scene.show_backup();scene.backup_text.text=campaign_text;scene.restore_backup()
		assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
		var stable:String=scene.campaign.export_backup()
		var prep:=FileAccess.get_file_as_string("res://tests/fixtures/v830-%s-prep.json" % type)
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
		assert(b.towers.size()==2 and b.towers[-1].type=="blade" and b.towers[-1].level==2)
		assert(b.gold==(386 if realm==7 else 804))
		assert(b.hero_cell==b.path[1] and f.realm_portal_key==theme and f.realm_shrine_key==theme)
		assert(f.static_display.show_behind_parent and f.static_display.mouse_filter==Control.MOUSE_FILTER_IGNORE)
		assert(b.guardian_cues.is_empty() and b.hero_relocation_fx.is_empty())
		assert(scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
		scene.roster_buttons.blade.pressed.emit()
		var pad:=free_pad(b)
		var initial:int=b.gold
		scene._tile(pad)
		assert(b.towers.size()==3 and b.gold==initial-int(b.data.towers.blade.cost))
		var t:Dictionary=b.tower_at(pad)
		assert(b.guardian_cues[t.id].kind=="deploy")
		var price:int=b.upgrade_price(pad)
		scene.upgrade_button.pressed.emit()
		assert(t.level==2 and b.guardian_cues[t.id].kind=="upgrade" and b.gold==initial-int(b.data.towers.blade.cost)-price)
		var updated:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
		assert(updated!=snapshot)
		scene.launch.pressed.emit()
		var pulses:Dictionary={}
		for i in range(100):
			b.step(.025)
			for lane in b.gate_spawn_pulses:pulses[lane]=true
			if b.hero_cd<=0.0 and pulses.size()==2:break
		assert(pulses.size()==2 and b.hero_cd<=0.0)
		scene.move_button.pressed.emit();scene._tile(Vector2i(b.path[3]))
		assert(b.hero_cell==b.path[3] and b.hero_relocation_fx.target==b.path[3])
		assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==updated)
		assert(scene.checkpoint.discard())
		for suffix in ["",".bak",".tmp"]:
			if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
		print("NATIVE_V830_SANCTUARY_TRANSFER ",type," actual placement/upgrade, dual gate pulses, relocation, new shrine and exact save")
	print("NATIVE_V830_SANCTUARY_TRANSFER PASS both original earned V830 preparations")
	quit()
