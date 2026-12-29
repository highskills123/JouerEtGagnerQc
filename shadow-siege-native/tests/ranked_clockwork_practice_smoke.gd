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
	var button:=lobby.clockwork_practice_button
	assert(not lobby.client.connected and button.visible and not button.disabled)
	var buttons:Array=[lobby.practice_button,lobby.moonbridge_practice_button,lobby.thunderforge_practice_button,button]
	for i in range(buttons.size()):
		assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(buttons[i].get_global_rect()))
		for j in range(i+1,buttons.size()):assert(not buttons[i].get_global_rect().intersects(buttons[j].get_global_rect()))
	button.pressed.emit();await process_frame;await process_frame
	assert(scene.clockwork_practice and scene.ranked_practice and scene.training and not scene.moonbridge_practice and not scene.crossroads_trial and not scene.clockwork_trial and not scene.thunderforge_practice)
	var real:=SiegeRankedDuel.new(scene.catalog,SiegeRankedDuel.CLOCKWORK_RULESET)
	var b:SiegeBattle=scene.battle
	assert(b.map==real.boards[0].map and b.path==real.boards[0].path and b.alternate_path==real.boards[0].alternate_path and b.blocked_cells==real.boards[0].blocked_cells)
	assert(b.gold==900 and b.lives==10 and b.guardian_access==real.boards[0].guardian_access and scene.roster_buttons.size()==8)
	var art:=load("res://assets/ranked-clockwork-painted.webp") as Texture2D
	assert(art!=null and art.get_size()==Vector2(1402,1122) and scene.field.backdrop==art)
	var arena:=SiegeRankedArena.new();arena.setup(scene.catalog,SiegeRankedDuel.CLOCKWORK_RULESET);root.add_child(arena)
	assert(arena.terrain.background==art and arena.routes[0]==b.path and arena.routes[1]==b.alternate_path)
	assert(scene.field.realm_portal_key=="clockwork" and scene.field.realm_shrine_key=="clockwork")
	assert(arena.terrain.portal_art==scene.field.realm_portal_art and arena.terrain.shrine_art==scene.field.realm_shrine_art)
	for landmark in [arena.terrain.portal_art,arena.terrain.shrine_art]:
		assert(landmark.get_size()==Vector2(768,768) and landmark.get_image().get_pixel(0,0).a==0.0)
	arena.queue_free()
	assert(b.move_hero(Vector2i(6,2)))
	for t in [[3,2,"frost"],[4,2,"spirit"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]]:assert(b.place(Vector2i(t[0],t[1]),t[2]))
	for wave in range(3):
		assert(b.begin_wave())
		for i in range(5000):
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if wave==0:b.place(Vector2i(3,3),"flame")
		elif wave==1:
			b.place(Vector2i(7,2),"thunder");b.upgrade(Vector2i(3,2))
	assert(b.phase=="won" and b.lives==10 and b.kills==30 and b.chronolocks_broken==2 and scene.title_label.text.contains("PRACTICE CLEARED"))
	scene.confirm_leave();await process_frame;await process_frame
	assert(scene.ranked_lobby!=null and scene.battle==null and scene.ranked_lobby.clockwork_practice_button.visible)
	assert(scene.campaign.export_backup()==campaign and scene.checkpoint.export_checkpoint(scene.catalog,scene.campaign.unlocked)==prep and scene.export_mastery()==mastery)
	scene.start(13,true);await process_frame
	assert(scene.clockwork_trial and not scene.clockwork_practice and not scene.ranked_practice)
	scene.start(0);await process_frame
	assert(not scene.clockwork_practice and not scene.field.clockwork_arena and scene.field.backdrop_path==scene.field.PAINTED_REALMS[0] and scene.field.realm_portal_key=="sakura" and scene.field.realm_shrine_key=="sakura")
	scene.queue_free();await process_frame
	print("NATIVE_CLOCKWORK_PRACTICE PASS native offline painted arena selection, actual fair fixed kit and Chronarch interrupted twice, perfect 10/10 30/30, PvP return and all saves unchanged")
	quit()
