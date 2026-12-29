extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;scene.set_process(false)
	scene.start(0);await process_frame
	assert(scene.battle.place(Vector2i(1,3),"spirit"))
	scene.save_battle_checkpoint()
	var original:String=scene.campaign.export_backup()
	var prep:String=scene.checkpoint.export_checkpoint(scene.catalog,scene.campaign.unlocked)
	assert(not prep.is_empty())
	var mastery:String=scene.export_mastery()
	scene.show_ranked_lobby();await process_frame;await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby
	assert(not lobby.client.connected and not lobby.practice_button.disabled and lobby.practice_button.visible)
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.practice_button.get_global_rect()))
	lobby.practice_button.pressed.emit();await process_frame;await process_frame
	assert(scene.ranked_practice and scene.training and scene.crossroads_trial and scene.ranked_lobby==null)
	var b:SiegeBattle=scene.battle
	var real:=SiegeRankedDuel.new(scene.catalog)
	assert(b.map==real.boards[0].map and b.path==real.boards[0].path and b.alternate_path==real.boards[0].alternate_path and b.blocked_cells==real.boards[0].blocked_cells)
	assert(b.gold==720 and b.lives==10 and b.guardian_capacity==12 and b.guardian_access==real.boards[0].guardian_access and scene.roster_buttons.size()==8)
	assert(not b.place(Vector2i(1,3),"oath"))
	for pair in [[Vector2i(4,2),"spirit"],[Vector2i(5,2),"frost"],[Vector2i(7,2),"tide"],[Vector2i(7,0),"prism"],[Vector2i(2,3),"blade"],[Vector2i(4,3),"spirit"]]:assert(b.place(pair[0],pair[1]))
	for wave in range(3):
		if b.phase!="build":break
		assert(b.begin_wave())
		for i in range(5000):
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if b.phase!="build":break
		if wave==0:
			assert(b.place(Vector2i(5,3),"flame"))
			b.place(Vector2i(8,0),"spirit")
		elif wave==1:
			assert(b.place(Vector2i(8,2),"glacier"))
			b.upgrade(Vector2i(7,0))
	assert(b.phase=="won" and scene.title_label.text.contains("PRACTICE CLEARED"))
	assert(scene.campaign.export_backup()==original and scene.checkpoint.export_checkpoint(scene.catalog,scene.campaign.unlocked)==prep and scene.export_mastery()==mastery)
	scene.start(28,true);await process_frame
	assert(not scene.ranked_practice and scene.battle.guardian_access.is_empty() and scene.roster_buttons.size()>8)
	scene.queue_free();await process_frame
	print("NATIVE_RANKED_OFFLINE_PRACTICE PASS disconnected native entry, exact competitive kit/terrain, earned actual win, no ranked/campaign/training progress mutation")
	quit()
