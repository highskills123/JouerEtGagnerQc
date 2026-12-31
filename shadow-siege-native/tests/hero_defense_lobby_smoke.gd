extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func touch(lobby:SiegeHeroDefenseLobby,cell:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.index=0;e.position=lobby.arena.point(Vector2(cell));e.pressed=true;lobby.arena._gui_input(e)
	e.pressed=false;lobby.arena._gui_input(e)
func play(lobby:SiegeHeroDefenseLobby,id:String,hard:bool)->void:
	lobby.hero_buttons[id].pressed.emit()
	if hard:lobby.heroic_button.pressed.emit()
	else:lobby.story_button.pressed.emit()
	assert(lobby.hero_portrait.texture.resource_path.contains(SiegeSharedActors.HERO_IDLE[id]))
	lobby.play_button.pressed.emit();await process_frame;await process_frame
	var b:=lobby.battle
	assert(b.hero_id==id and b.heroic==hard and lobby.arena.extent==Vector2i(14,9))
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(view.encloses(lobby.arena.get_global_rect()) and view.encloses(lobby.gear_buttons.edge.get_global_rect()) and view.encloses(lobby.start_button.get_global_rect()))
	assert(lobby.solo_stats.shrine.meter.value==1.0 and lobby.solo_stats.wave.meter.value==0.0 and lobby.solo_stats.level.meter.value==0.0 and SiegeSoloHud.evidence(lobby.solo_stats)=="1000 0 0")
	for card in lobby.solo_stats.values():assert(view.encloses(card.panel.get_global_rect()) and card.icon.texture!=null)
	assert(lobby.start_button.icon==SiegeSoloHud.ACTIONS.wave and lobby.spell_button.icon==SiegeSoloHud.ACTIONS.spell)
	var before:=float(b.hero.damage)
	var edge:=b.equipment_preview("edge")
	assert(edge.price==85 and edge.tier==1 and edge.before==b.hero and edge.after.damage>before and lobby.gear_buttons.edge.text.contains("+%.1f ATK"%(float(edge.after.damage)-before)))
	assert(b.gold==220 and b.equipment.edge==0 and b.hero.damage==before)
	lobby.gear_buttons.edge.pressed.emit();assert(b.hero==edge.after)
	var focus:=b.equipment_preview("focus")
	assert(focus.price==95 and focus.after.cooldown<=focus.before.cooldown and focus.after.skillDamage>focus.before.skillDamage)
	lobby.gear_buttons.focus.pressed.emit();assert(b.hero==focus.after)
	var stride:=b.equipment_preview("stride")
	assert(stride.after.range>stride.before.range and stride.after.interval<stride.before.interval and b.gold==40 and b.equipment.stride==0)
	assert(b.gold==40 and b.equipment.edge==1 and b.equipment.focus==1 and float(b.hero.damage)>before)
	var cell:=Vector2i(b.path[4]);touch(lobby,cell);assert(Vector2i(b.hero_cell)==cell)
	assert(lobby.arena.state.shrine_guardian.hero_id==id)
	for wave in range(1,6):
		lobby.start_button.pressed.emit();assert(b.phase=="wave" and lobby.gear_buttons.edge.disabled)
		if wave==1:
			lobby.pause_button.pressed.emit();var elapsed:=b.elapsed;lobby.advance_simulation(.25);assert(b.elapsed==elapsed);lobby.pause_button.pressed.emit()
		for i in range(6500):
			if b.hero_cd<=0 and not b.enemies.is_empty():
				var target:Dictionary=b.enemies[0]
				for enemy in b.enemies:
					if enemy.progress>target.progress:target=enemy
				var p:=Vector2i(b.point(target).round())
				if b.path_cells.has(p) and Vector2i(b.hero_cell)!=p:touch(lobby,p)
			if b.skill_cd<=0 and not b.enemies.is_empty() and (b.enemies.size()>=2 or wave>=4):
				lobby.spell_button.pressed.emit();touch(lobby,Vector2i(b.point(b.enemies[0]).round()))
			lobby.advance_simulation(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="build":
			for kind in ["edge","focus","stride"]:
				if not lobby.gear_buttons[kind].disabled:lobby.gear_buttons[kind].pressed.emit()
		assert(b.phase in ["build","won"])
		assert(is_equal_approx(lobby.solo_stats.wave.meter.value,float(wave)/5.0) and is_equal_approx(lobby.solo_stats.shrine.meter.value,float(b.lives)/b.max_lives))
		assert(is_equal_approx(lobby.solo_stats.level.meter.value,float(b.earned_xp%SiegeHeroDefenseBattle.XP_PER_LEVEL)/SiegeHeroDefenseBattle.XP_PER_LEVEL) and lobby.level_label.text.contains(str(b.earned_xp)))
	assert(b.phase=="won" and b.hero_level>1 and b.spell_casts>0 and b.towers.is_empty())
	assert(lobby.message_label.text.contains("VICTORY"))
	print("HERO_UI_REAL ",id," heroic ",hard," ",b.lives,"/",b.max_lives,", level ",b.hero_level)
	lobby.start_button.pressed.emit();await process_frame
	assert(not lobby.in_battle and lobby.hero_buttons.size()==7)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	var hero:=find_button(scene,"HERO DEFENSE");assert(hero!=null and scene.get_viewport_rect().encloses(hero.get_global_rect()))
	hero.pressed.emit();await process_frame;await process_frame
	var lobby:SiegeHeroDefenseLobby=scene.hero_defense_lobby;assert(lobby.hero_buttons.size()==7 and scene.get_viewport_rect().encloses(lobby.play_button.get_global_rect()))
	await play(lobby,"yuki",false);await play(lobby,"akira",true)
	assert(scene.campaign.export_backup()==stable)
	scene.handle_native_back();await process_frame;assert(scene.custom_games_open)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_HERO_DEFENSE_LOBBY PASS actual native hero selection, temporary gear, touch moves/spells, story/heroic complete runs and campaign exact")
	quit()
