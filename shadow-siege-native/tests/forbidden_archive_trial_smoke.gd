extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const PACK=preload("res://scripts/mastery_backup.gd")
const TRAINING=preload("res://scripts/training.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var campaign_before:String=scene.campaign.export_backup()
	var old_map:Dictionary=scene.catalog.maps[14].duplicate(true)
	var path:="user://forbidden-archive-test.json"
	scene.forbidden_archive_journal=TRAINING.new(path)
	var old_daily=scene.daily_rotation_catalog().map(func(row):return int(row[0]))
	assert(old_daily.size()==18 and 31 not in old_daily and 35 not in old_daily)
	var before:=PACK.snapshot(scene.training_catalog(),scene.daily_record,scene.survival_record)
	assert(not before.trials.has("35"))
	var legacy:=before.duplicate(true);legacy.trials.erase("35")
	var ids:Array=scene.training_catalog().map(func(row):return int(row[0]))
	assert(PACK.decode(JSON.stringify(legacy),ids,old_daily)==legacy)
	scene.home_modes.pressed.emit();await process_frame
	assert("20 TRIALS" in scene.home_training_hall.text)
	scene.home_training_hall.pressed.emit();await process_frame
	assert(scene.training_hall_buttons.size()==20 and scene.training_hall_buttons.has(35))
	assert(scene.training_hall_buttons[35].icon.resource_path.ends_with("forbidden-archive-painted.webp") and scene.training_hall_buttons[35].icon.get_width()==480)
	scene.training_hall_buttons[35].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.forbidden_archive_trial and not scene.archive_trial and not scene.rune_trial)
	assert(b.map.name=="Forbidden Archive" and b.hero_id=="ren" and b.alternate_path.size()==14 and b.towers.size()==2 and b.max_lives==12)
	assert(scene.field.backdrop_path.ends_with("forbidden-archive-painted.webp") and scene.field.backdrop.get_width()==1920 and scene.field.backdrop.get_height()==1536)
	assert(scene.field.realm_portal_key=="forbidden" and scene.field.realm_shrine_key=="forbidden")
	for art in [scene.field.realm_portal_art,scene.field.realm_shrine_art]:
		assert(art.get_width()==768 and art.get_height()==768)
		var img:Image=art.get_image()
		if img.is_compressed():assert(img.decompress()==OK)
		assert(img.detect_alpha()!=Image.ALPHA_NONE)
	assert(scene.field.realm_portal_art!=scene.field.realm_shrine_art and scene.field.static_gate_landmark_entries(60).size()==2)
	assert(scene.field.route_edge_color(false)!=scene.field.route_edge_color(true) and scene.field.route_surface_tint(Color.WHITE,false)!=scene.field.route_surface_tint(Color.WHITE,true))
	assert(scene.field.gate_pulse_color()==Color("#eac4ff"))

	assert(scene.catalog.maps[14]==old_map and DATA.new(scene.catalog,14,"normal").alternate_path.is_empty())
	assert(not b.place(Vector2i(5,6),"spirit") and not b.place(Vector2i(3,6),"spirit"))
	for entry in [[Vector2i(5,1),"spirit"],[Vector2i(1,3),"spirit"],[Vector2i(3,3),"spirit"],[Vector2i(3,4),"spirit"],[Vector2i(5,3),"spirit"],[Vector2i(7,5),"spirit"],[Vector2i(7,2),"spirit"],[Vector2i(9,4),"prism"],[Vector2i(9,2),"frost"],[Vector2i(7,7),"frost"],[Vector2i(2,6),"spirit"],[Vector2i(0,2),"frost"]]:
		assert(b.place(entry[0],entry[1]))
		if entry[1]=="spirit":b.set_priority(entry[0],"boss")
	assert(b.gold==215)
	var boss_lanes:Dictionary={}
	for wave in range(2):
		assert(b.begin_wave())
		for i in range(16000):
			for e in b.enemies:
				if e.type in ["archivist","chronarch"]:boss_lanes[e.type]=e.lane
				if e.type=="archivist" and e.study_charge>0 and b.hero_cd<=0 and b.hero_cell.distance_to(b.point(e))>1.2:
					var nearest:Vector2=b.path[0]
					for tile in b.path:
						if tile.distance_to(b.point(e))<nearest.distance_to(b.point(e)):nearest=tile
					assert(b.move_hero(Vector2i(nearest)))
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if wave==0:assert(b.phase=="build" and b.archive_seals_broken==2 and b.chronolocks_broken==0)
	print("FORBIDDEN_ARCHIVE_RESULT ",b.phase," ",b.lives," ",b.archive_seals_broken," ",b.chronolocks_broken)
	assert(b.phase=="won" and b.lives==12 and b.archive_seals_broken==2 and b.chronolocks_broken==2 and boss_lanes=={"archivist":0,"chronarch":1})
	assert(scene.forbidden_archive_journal.clears==1 and scene.forbidden_archive_journal.perfect==1)
	assert(scene.archive_journal.clears==0 and scene.clockwork_journal.clears==0 and scene.campaign.export_backup()==campaign_before and scene.catalog.maps[14]==old_map)
	scene._battle_finished(true);assert(scene.forbidden_archive_journal.clears==1)
	assert(scene.training_hint().begins_with("Seals 2/2 • Locks 2/2"))
	var after:=PACK.snapshot(scene.training_catalog(),scene.daily_record,scene.survival_record)
	assert(after.trials["35"]=={"clears":1,"perfect":1} and after.days==before.days)
	assert(TRAINING.new(path).perfect==1)
	scene.show_training_hall();await process_frame
	scene.training_filter_buttons.perfect.pressed.emit()
	assert(scene.training_hall_buttons[35].visible and not scene.training_hall_buttons[25].visible)
	scene.start(25,true);await process_frame
	assert(scene.archive_trial and not scene.forbidden_archive_trial and scene.battle.map.waves==1 and scene.battle.alternate_path.is_empty() and scene.field.backdrop_path.ends_with("celestial-archive-painted.webp") and scene.field.realm_portal_key=="default" and scene.field.realm_shrine_key=="default")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_FORBIDDEN_ARCHIVE PASS independent dual-gate two-boss trial, legal 12/12 win and four genuine interrupts, legacy mastery import and daily unchanged")
	quit()
