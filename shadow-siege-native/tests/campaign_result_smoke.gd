extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://campaign-result-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	scene.campaign=campaign_script.new(25,path)
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.place(Vector2i(4,3),"spirit") and b.place(Vector2i(2,3),"blade"))
	for wave in range(1,int(b.map.waves)+1):
		for cell in [Vector2i(5,3),Vector2i(4,4),Vector2i(5,4),Vector2i(4,2),Vector2i(7,2),Vector2i(5,2),Vector2i(7,3),Vector2i(8,2)]:
			if b.gold>=125:b.place(cell,"spirit")
		for t in b.towers:
			if b.gold>=300:b.upgrade(t.cell)
		assert(b.begin_wave())
		for tick in range(40000):
			if b.phase!="wave":break
			if b.skill_cd<=0 and not b.enemies.is_empty():b.cast(Vector2i(b.point(b.enemies[0]).round()))
			b.step(0.05)
		if b.phase=="lost":break
	await process_frame
	assert(b.phase=="won" and is_instance_valid(scene.result_overlay))
	assert(scene.campaign.unlocked==2 and scene.result_next!=null)
	assert(scene.campaign.total_stars()==3 and scene.result_unlocks!=null and "6 NEW GUARDIANS" in scene.result_unlocks.text and "Ember Gold" in scene.result_unlocks.text)
	assert(scene.campaign.unlocks_between(scene.catalog,3,3).guardians.is_empty())
	assert("Waves 10/10" in scene.result_summary.text and scene.result_stars.text.length()==3)
	assert(scene.result_next.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	assert(scene.result_realm_art.texture==load(scene.realm_preview_path(0)))
	assert(scene.result_hero_art.texture==scene.hero_portrait(b.hero_id,b.hero_skin_id))
	assert(scene.result_copy!=null and "Sakura Gate (Story) ★★★" in scene.result_share_text and "Waves 10/10" in scene.result_share_text)
	assert(str(b.kills)+" foes defeated" in scene.result_share_text and scene.result_copy.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	assert(scene.result_home.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	var saved:String=scene.campaign.export_backup()
	scene.result_next.pressed.emit();await process_frame
	assert(scene.realm_index==1 and scene.result_overlay==null and scene.campaign.export_backup()==saved)
	var next=scene.battle;assert(next.begin_wave())
	next.lives=0;next.step(0.1);await process_frame
	assert(next.phase=="lost" and scene.result_stars.text=="☆☆☆" and scene.result_next==null and scene.result_copy==null and scene.result_share_text=="" and scene.campaign.export_backup()==saved)
	scene.result_retry.pressed.emit();await process_frame
	assert(scene.realm_index==1 and scene.battle.phase=="build" and scene.campaign.export_backup()==saved)
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_CAMPAIGN_RESULT PASS real full realm victory, result data, next realm, defeat and safe retry")
	quit()
