extends SceneTree
func _initialize()->void:call_deferred("run")
func button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for c in node.get_children():
		var result:=button(c,caption)
		if result!=null:return result
	return null
func tap(a:SiegeCoopHeroArena,cell:Vector2i)->void:
	var input:=InputEventScreenTouch.new();input.index=0;input.position=a.point(Vector2(cell));input.pressed=true;a._gui_input(input)
	input.pressed=false;a._gui_input(input)
func play(scene:Node,n:int,hard:bool)->void:
	var lobby:SiegeCoopHeroLobby=scene.coop_hero_lobby
	lobby.hero_buttons["yuki"].pressed.emit();lobby.size_buttons[n].pressed.emit();lobby.hard_buttons[hard].pressed.emit()
	button(lobby,"PLAY OFFLINE CO-OP").pressed.emit();await process_frame;await process_frame
	var p:=lobby.practice;var b:=p.match_game.game
	assert(b.team_size==n and b.heroic==hard and b.hero_id=="yuki")
	var view:Rect2=scene.get_viewport_rect()
	assert(view.encloses(lobby.arena.get_global_rect()) and view.encloses(lobby.start_button.get_global_rect()) and view.encloses(lobby.spell_button.get_global_rect()))
	assert(lobby.solo_stats.shrine.meter.value==1.0 and lobby.solo_stats.wave.meter.value==0.0 and lobby.solo_stats.level.meter.visible)
	for card in lobby.solo_stats.values():assert(view.encloses(card.panel.get_global_rect()))
	assert(lobby.start_button.icon==SiegeSoloHud.ACTIONS.wave and lobby.spell_button.icon==SiegeSoloHud.ACTIONS.spell)
	lobby.gear_buttons.edge.pressed.emit();lobby.gear_buttons.focus.pressed.emit()
	assert(b.gold==40 and b.equipment.edge==1 and b.equipment.focus==1)
	lobby.start_button.pressed.emit();assert(b.phase=="wave")
	lobby.pause_button.pressed.emit();var frozen:=p.match_game.tick
	for i in range(15):lobby.advance(.1)
	assert(p.match_game.tick==frozen);lobby.pause_button.pressed.emit()
	var moves:=0;var spells:=0;var ai_spells:=false;var ai_gear:=false
	for tick in range(12000):
		if p.match_game.finished:break
		if b.phase=="build":
			for kind in ["edge","focus","stride"]:
				if not lobby.gear_buttons[kind].disabled:lobby.gear_buttons[kind].pressed.emit()
			lobby.start_button.pressed.emit()
		elif not b.enemies.is_empty():
			var e:Dictionary=b.enemies[0]
			for other in b.enemies:
				if other.progress>e.progress:e=other
			var tile:=Vector2i(b.point(e).round())
			if b.hero_cd<=0 and b.path_cells.has(tile) and tile!=Vector2i(b.hero_cell):
				tap(lobby.arena,tile);moves+=1
			if not lobby.spell_button.disabled and (b.enemies.size()>=2 or b.wave>=4):
				lobby.spell_button.pressed.emit();tap(lobby.arena,tile);spells+=1
		lobby.advance(1.0/30.0)
		for i in range(1,n):
			var s:=b.seat_state(i)
			if s.casts>0:ai_spells=true
			if s.gear.edge>0:ai_gear=true
	assert(p.match_game.finished and p.match_game.result.won and b.lives>0 and moves>0 and spells>0 and b.spell_casts>0 and ai_spells and ai_gear)
	assert(lobby.message_label.text.contains("VICTORY") and lobby.arena.state.heroes.size()==n)
	assert(lobby.solo_stats.wave.meter.value==1.0 and is_equal_approx(lobby.solo_stats.shrine.meter.value,float(b.lives)/b.max_lives))
	assert(lobby.solo_stats.level.label.text=="TEAM LV %d"%b.hero_level and is_equal_approx(lobby.solo_stats.level.meter.value,float(b.earned_xp%SiegeHeroDefenseBattle.XP_PER_LEVEL)/SiegeHeroDefenseBattle.XP_PER_LEVEL))
	var key:="coop:%d:%s"%[n,"heroic" if hard else "story"]
	var row:=lobby.records.get_record(key)
	assert(lobby.record_saved and row.plays==1 and row.wins==1 and row.best_waves==5 and row.best_lives==b.lives and row.best_level==b.hero_level)
	assert(not lobby.records.record_coop(p) and not lobby.records.record_solo(b) and lobby.records.get_record("hero:story:yuki").plays==0)
	print("COOP UI REAL ",n," heroes ",hard," result ",p.match_game.result," actual human moves ",moves," casts ",b.spell_casts)
	lobby.start_button.pressed.emit();await process_frame
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var old:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;button(scene,"CUSTOM GAMES").pressed.emit();await process_frame
	button(scene,"HERO DEFENSE").pressed.emit();await process_frame;await process_frame
	var entry:=button(scene,"CO-OP • 2 OR 4 HEROES");assert(entry!=null and scene.get_viewport_rect().encloses(entry.get_global_rect()))
	entry.pressed.emit();await process_frame;await process_frame
	await play(scene,2,false);await play(scene,4,true)
	var local_entry:=button(scene,"PRIVATE LOCAL CO-OP TEST");assert(local_entry!=null and scene.get_viewport_rect().encloses(local_entry.get_global_rect()))
	local_entry.pressed.emit();await process_frame;await process_frame
	assert(scene.coop_hero_lobby is SiegeCoopHeroNetworkLobby and not scene.coop_hero_lobby.client.connected and scene.coop_hero_lobby.port==9082)
	scene.handle_native_back();await process_frame;assert(is_instance_valid(scene.coop_hero_lobby) and not scene.coop_hero_lobby is SiegeCoopHeroNetworkLobby)
	assert(scene.campaign.export_backup()==old)
	var journal:=SiegeCustomRecords.new();var copy:=SiegeCustomRecords.new("user://coop-records-restore.json")
	assert(copy.import_backup(journal.export_backup()).ok and copy.records==journal.records)
	assert(copy.get_record("coop:2:story").wins==1 and copy.get_record("coop:4:heroic").wins==1)
	var invalid:=copy.records.duplicate(true);invalid["coop:4:heroic"].best_lives=17
	assert(not SiegeCustomRecords.valid({"schema":1,"records":invalid}))
	scene.handle_native_back();await process_frame;assert(is_instance_valid(scene.hero_defense_lobby))
	scene.handle_native_back();await process_frame;assert(scene.custom_games_open)
	button(scene,"PERSONAL BESTS").pressed.emit();await process_frame;await process_frame
	assert(scene.custom_journal.caption("coop:4:heroic").contains("4 HEROES") and scene.custom_journal.row_labels.size()==2)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_COOP_HERO_LOBBY PASS native two/four real allied heroes, honest offline AI label, legal human taps, independent AI gear/spells and complete fights")
	quit()
