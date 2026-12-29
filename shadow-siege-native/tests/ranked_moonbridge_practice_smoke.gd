extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;scene.set_process(false)
	scene.start(0);await process_frame
	assert(scene.battle.place(Vector2i(1,3),"spirit"));scene.save_battle_checkpoint()
	var campaign:String=scene.campaign.export_backup()
	var prep:String=scene.checkpoint.export_checkpoint(scene.catalog,scene.campaign.unlocked)
	var mastery:String=scene.export_mastery()
	scene.show_ranked_lobby();await process_frame;await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby
	var moon:=lobby.moonbridge_practice_button
	assert(not lobby.client.connected and not moon.disabled and moon.visible)
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(moon.get_global_rect()))
	assert(not moon.get_global_rect().intersects(lobby.practice_button.get_global_rect()))
	moon.pressed.emit();await process_frame;await process_frame
	assert(scene.moonbridge_practice and scene.ranked_practice and scene.training and not scene.crossroads_trial)
	var real:=SiegeRankedDuel.new(scene.catalog,SiegeRankedDuel.MOONBRIDGE_RULESET)
	var b:SiegeBattle=scene.battle
	assert(b.map==real.boards[0].map and b.path==real.boards[0].path and b.alternate_path==real.boards[0].alternate_path and b.blocked_cells==real.boards[0].blocked_cells)
	assert(b.hero_id=="akira" and b.gold==720 and b.lives==10 and b.guardian_capacity==12 and b.guardian_access==real.boards[0].guardian_access and scene.roster_buttons.size()==8)
	assert(not b.place(Vector2i(9,0),"spirit") and not b.place(Vector2i(8,1),"spirit"))
	for t in [[3,2,"spirit"],[4,5,"spirit"],[6,3,"frost"],[6,4,"spirit"],[7,2,"prism"],[5,1,"blade"]]:assert(b.place(Vector2i(t[0],t[1]),t[2]))
	for wave in range(3):
		assert(b.begin_wave())
		for i in range(5000):
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if wave==0:
			assert(b.phase=="build" and b.place(Vector2i(8,4),"flame"))
			b.place(Vector2i(2,5),"spirit")
		elif wave==1:
			assert(b.phase=="build" and b.place(Vector2i(8,5),"glacier"))
			b.upgrade(Vector2i(6,4))
	assert(b.phase=="won" and b.lives==10 and b.kills==30 and scene.title_label.text.contains("PRACTICE CLEARED"))
	scene.confirm_leave();await process_frame;await process_frame
	assert(scene.ranked_lobby!=null and scene.battle==null and scene.ranked_lobby.moonbridge_practice_button.visible)
	assert(scene.campaign.export_backup()==campaign and scene.checkpoint.export_checkpoint(scene.catalog,scene.campaign.unlocked)==prep and scene.export_mastery()==mastery)
	scene.ranked_lobby.practice_button.pressed.emit();await process_frame
	assert(scene.ranked_practice and scene.crossroads_trial and not scene.moonbridge_practice and scene.battle.map.name=="Sakura Crossroads")
	scene.queue_free();await process_frame
	print("NATIVE_MOONBRIDGE_PRACTICE PASS actual native offline selection, two distinct fair arenas, earned perfect 10/10 and 30/30 foes, return to PvP, no save or ladder mutation")
	quit()
