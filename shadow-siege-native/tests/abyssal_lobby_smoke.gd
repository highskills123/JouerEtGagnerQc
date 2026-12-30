extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func touch(l:SiegeAbyssalLobby,p:Vector2i)->void:
	var t:=InputEventScreenTouch.new();t.index=0;t.position=l.arena.point(Vector2(p));t.pressed=true;l.arena._gui_input(t);t.pressed=false;l.arena._gui_input(t)
func best(l:SiegeAbyssalLobby,id:String)->Vector2i:
	var b:=l.battle;var reach:=float(b.data.towers[id].range);var cell:=Vector2i(-1,-1);var score:float=0
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var p:=Vector2i(x,y)
			if not l.arena.build_hint(p):continue
			var n:=0.0
			for route in [b.path,b.alternate_path]:
				for i in range(route.size()):
					if Vector2(p).distance_to(route[i])<=reach:n+=1.0+float(route.size()-i)*.001
			if n>score:score=n;cell=p
	return cell
func buy(l:SiegeAbyssalLobby,id:String)->void:
	var b:=l.battle
	if b.gold<int(b.data.towers[id].cost) or b.towers.size()>=b.guardian_capacity:return
	l.roster_buttons[id].pressed.emit();var p:=best(l,id)
	assert(p.x>=0);touch(l,p)
	assert(not l.build_button.disabled);var old:=b.gold;l.build_button.pressed.emit()
	assert(b.gold==old-int(b.data.towers[id].cost) and b.tower_at(p).type==id and l.upgrade_button.icon==SiegeGuardianTierFX.badge_icon(2))
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var before:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	for caption in ["SHARED SIEGE • OFFLINE","TOWER WARS","MAZE TD","HERO DEFENSE","RUNE DRAFT","ABYSSAL CONVERGENCE","SHARED SIEGE • PRIVATE","PERSONAL BESTS"]:
		var c:=find_button(scene,caption);assert(c!=null and scene.get_viewport_rect().encloses(c.get_global_rect()),caption)
	find_button(scene,"ABYSSAL CONVERGENCE").pressed.emit();await process_frame;await process_frame
	var l:SiegeAbyssalLobby=scene.abyssal_lobby
	l.hero_buttons["yuki"].pressed.emit();l.story_button.pressed.emit();l.play_button.pressed.emit();await process_frame;await process_frame
	var b:=l.battle
	assert(b.hero_id=="yuki" and not b.heroic and l.roster_buttons.size()==16)
	assert(scene.get_viewport_rect().encloses(l.arena.get_global_rect()) and scene.get_viewport_rect().encloses(l.wave_button.get_global_rect()))
	# All sixteen original tower cards remain reachable via the real scroll.
	l.roster.scroll_horizontal=int(l.roster.get_h_scroll_bar().max_value);await process_frame
	assert(l.roster.get_global_rect().encloses(l.roster_buttons["dial"].get_global_rect()))
	l.roster.scroll_horizontal=0;await process_frame
	for id in ["spirit","spirit","frost","flame","blade"]:buy(l,id)
	var casts:=0;var seen:Dictionary={}
	for w in range(1,6):
		if w>1:
			for id in ["spirit","prism","frost","flame"]:buy(l,id)
			for t in b.towers:
				if b.upgrade_price_for_tower(t)>0 and b.gold>=b.upgrade_price_for_tower(t):touch(l,t.cell);l.upgrade_button.pressed.emit()
		l.wave_button.pressed.emit();assert(b.phase=="wave")
		if w==1:
			l.pause_button.pressed.emit();var time:=b.elapsed
			for i in range(10):l.advance(.2)
			assert(b.elapsed==time)
			l.pause_button.pressed.emit()
		for i in range(5000):
			if b.skill_cd<=0 and not b.enemies.is_empty():
				var target:Dictionary=b.enemies[0]
				for e in b.enemies:
					if b.threat_progress(e)>b.threat_progress(target):target=e
				l.spell_button.pressed.emit();touch(l,Vector2i(b.point(target).round()))
				if b.skill_cd>0:casts+=1
			l.advance(.1)
			for e in l.arena.state.enemies:seen[e.lane]=true
			if b.phase!="wave":break
		assert(b.phase=="build" and b.cleared==w)
		var rec:=SiegeCustomRecords.new().get_record("abyss:story")
		assert(rec.plays==1 and rec.best_waves==w and rec.best_lives==b.last_clear_lives and rec.best_kills==b.last_clear_kills and rec.last=="active")
	assert(casts>0 and seen.size()==2 and b.reward_pending and l.reward_row.visible and l.wave_button.disabled)
	var gold:=b.gold;l.reinforce_button.pressed.emit()
	assert(b.gold==gold+180 and not l.reward_row.visible and not l.wave_button.disabled)
	scene.handle_native_back();await process_frame;assert(is_instance_valid(l.leave_dialog))
	scene.handle_native_back();await process_frame;assert(not is_instance_valid(l.leave_dialog) and not l.paused)
	scene.handle_native_back();await process_frame;l.leave_dialog.confirmed.emit();await process_frame
	assert(scene.custom_games_open and scene.campaign.export_backup()==before)
	var final:=SiegeCustomRecords.new().get_record("abyss:story")
	assert(final.plays==1 and final.best_waves==5 and final.last=="retired" and final.wins==0)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_ABYSSAL_LOBBY PASS eight-card native hub, seven heroes, sixteen horizontal towers, actual dual-gate five-wave play, spell and pause, earned salvage, Back safely and campaign unchanged")
	quit()
