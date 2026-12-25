extends SceneTree
func _initialize()->void:call_deferred("run")
func fixture(kind:String)->String:
	return FileAccess.get_file_as_string("res://tests/fixtures/v920-nightmare-%s.json" % kind)
func run()->void:
	var pref=FileAccess.open("user://adventure-preferences-v1.json",FileAccess.WRITE)
	pref.store_string(fixture("preferences"));pref.close()
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	assert(scene.visual_quality=="balanced" and scene.chosen_hero=="yuki" and scene.chosen_difficulty=="nightmare")
	assert(scene.sound_enabled and is_equal_approx(scene.sound_volume,.35))
	scene.show_backup();scene.backup_text.text=fixture("campaign");scene.restore_backup()
	assert(scene.backup_notice.text=="Campaign restored and saved." and scene.campaign.total_stars()==75)
	var stable:String=scene.campaign.export_backup()
	scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=fixture("prep");scene.restore_battle_backup()
	assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
	var saved:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
	assert(JSON.parse_string(saved)==JSON.parse_string(fixture("prep")))
	scene.battle_backup_text.text="{}";scene.restore_battle_backup()
	assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==saved)
	scene.show_menu();await process_frame;scene.home_play.pressed.emit();await process_frame;await process_frame
	var b=scene.battle;assert(scene.realm_index==24 and b.hero_id=="yuki" and b.hero_skin_id=="moon")
	assert(b.gold==1752 and b.lives==10 and b.towers.size()==2 and b.tower_at(Vector2i(2,3)).priority=="strong")
	assert(not scene.guided_opening and not scene.opening_skill_ready())
	assert(scene.combat_audio.played_total==0)
	var cost:int=b.upgrade_price(Vector2i(2,3))
	assert(b.upgrade(Vector2i(2,3)) and b.gold==1752-cost and scene.combat_audio.players.has("upgrade"))
	var count:int=scene.combat_audio.played_total
	assert(not b.place(Vector2i(2,3),"blade") and scene.combat_audio.played_total==count)
	scene.launch.pressed.emit()
	for i in range(400):
		b.step(.025)
		if b.kills>0 or not b.attack_fx.is_empty():break
	assert(b.phase=="wave" and (b.kills>0 or not b.attack_fx.is_empty()))
	assert(scene.campaign.export_backup()==stable and scene.rift_journal.clears==0 and scene.daily_record.days.is_empty())
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_V920_NIGHTMARE_TRANSFER PASS exact V920 live UI campaign and preparation, actual saved preferences, real upgrade sound and live combat, corrupt restore preserved")
	quit()
