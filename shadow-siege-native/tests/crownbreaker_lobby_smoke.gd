extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func touch(l:SiegeCrownbreakerLobby,p:Vector2i)->void:
	var finger:=InputEventScreenTouch.new();finger.index=0;finger.position=l.arena.point(Vector2(p));finger.pressed=true;l.arena._gui_input(finger);finger.pressed=false;l.arena._gui_input(finger)
func buy(l:SiegeCrownbreakerLobby,kind:String)->bool:
	var b:=l.battle
	if b.gold<int(b.data.towers[kind].cost) or b.towers.size()>=b.guardian_capacity:return false
	l.roster_buttons[kind].pressed.emit();var p:=l.recommended_cell()
	if p.x<0:return false
	touch(l,p);assert(not l.build_button.disabled);l.build_button.pressed.emit();return not b.tower_at(p).is_empty()
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var original:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame
	find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	var card:=find_button(scene,"CROWNBREAKER SANCTUM");assert(card!=null and scene.get_viewport_rect().encloses(card.get_global_rect()))
	card.pressed.emit();await process_frame;await process_frame
	var l:SiegeCrownbreakerLobby=scene.crownbreaker_lobby
	assert(l.hero_buttons.size()==7 and scene.get_viewport_rect().encloses(l.play_button.get_global_rect()))
	assert(l.boss_buttons.size()==6)
	for id in l.boss_buttons:
		var control:Button=l.boss_buttons[id];assert(scene.get_viewport_rect().encloses(control.get_global_rect()) and control.icon!=null);control.pressed.emit();assert(l.boss_preview.text.contains(str(l.BOSS_TACTICS[id])))
	assert(l.battle==null and l.boss_preview.text.contains("2, 3, then 4"))
	l.hero_buttons["akira"].pressed.emit();l.story_button.pressed.emit();l.play_button.pressed.emit();await process_frame;await process_frame
	assert(l.roster_buttons.size()==19 and l.battle.hero_id=="akira" and not l.battle.heroic)
	for control in [l.build_button,l.wave_button,l.spell_button,l.move_button,l.roster_next,l.roster_prev,l.priority_button]:
		assert(scene.get_viewport_rect().encloses(control.get_global_rect()),control.text)
	l.roster_next.pressed.emit();await process_frame;assert(l.roster.scroll_horizontal>0)
	l.roster_prev.pressed.emit();await process_frame;assert(l.roster.scroll_horizontal==0)
	for id in ["spirit","spirit","frost","flame"]:assert(buy(l,id))
	var b:=l.battle
	touch(l,b.towers[0].cell);assert(not l.priority_button.disabled and l.priority_button.text=="TGT FIRST")
	for i in range(5):l.priority_button.pressed.emit()
	assert(b.towers[0].priority=="boss" and l.priority_button.text=="TGT BOSS")
	for i in range(3):l.priority_button.pressed.emit()
	assert(b.towers[0].priority=="first")
	var moves:=0;var spells:=0;var live_boss_bars:Dictionary={}
	for w in range(1,7):
		if w>1:
			assert(l.reward_row.visible and l.wave_button.disabled)
			var gold:=b.gold;l.reinforce_button.pressed.emit();assert(b.gold==gold+160 and not b.reward_pending)
			for id in ["spirit","prism","frost","nova","flame"]:buy(l,id)
			for t in b.towers:
				var price:=b.upgrade_price_for_tower(t)
				if price>0 and b.gold>=price:
					touch(l,t.cell)
					assert(not l.upgrade_button.disabled);l.upgrade_button.pressed.emit()
		assert(l.wave_button.text=="FIGHT BOSS %d"%w);l.wave_button.pressed.emit()
		if w==1:
			l.pause_button.pressed.emit();var elapsed:=b.elapsed;l.advance(.25);assert(b.elapsed==elapsed);l.pause_button.pressed.emit()
		for i in range(6000):
			var target:Dictionary={}
			for e in b.enemies:
				if e.type in b.BOSSES and e.hp>0:
					assert(is_equal_approx(l.boss_hp.value,float(e.hp)) and is_equal_approx(l.boss_hp.max_value,float(e.max_hp)))
					live_boss_bars[e.type]=true;target=e;break
			if target.is_empty() and not b.enemies.is_empty():target=b.enemies[0]
			if not target.is_empty():
				var p:=Vector2i(b.point(target).round())
				if not l.move_button.disabled and b.hero_cell.distance_to(Vector2(p))>1.0:
					l.move_button.pressed.emit();touch(l,p)
					if b.hero_cell==Vector2(p):moves+=1
				if not l.spell_button.disabled:
					l.spell_button.pressed.emit();touch(l,p)
					if b.skill_cd>0:spells+=1
			l.advance(.15)
			if b.phase!="wave":break
		print("CROWN UI REAL ",w," ",b.phase," ",b.lives)
		assert(b.cleared==w and b.defeated_bosses.has(b.BOSSES[w-1]))
	assert(b.phase=="won" and moves>0 and spells>0 and l.wave_button.text=="PLAY AGAIN" and live_boss_bars.size()==6 and l.boss_hp_label.text=="GAUNTLET COMPLETE")
	await process_frame;await process_frame
	assert(l.arena.get_global_rect().encloses((l.debrief.get_child(0) as Control).get_global_rect()) and scene.get_viewport_rect().encloses(l.wave_button.get_global_rect()))
	assert(is_instance_valid(l.debrief) and l.debrief.headline.text=="VICTORY" and l.debrief.summary.text.contains("6/6 BOSSES"))
	assert(l.debrief.result_text.contains("SHADOW SIEGE • VICTORY") and l.debrief.result_text.contains(str(b.max_lives)+" SHRINE"))
	l.debrief.copy_button.pressed.emit();assert(l.debrief.copy_button.text=="COPIED")
	assert(l.record_saved and b.custom_recorded and not l.records.record_crown(b))
	var win:=l.records.get_record("crown:story");assert(win.plays==1 and win.wins==1 and win.best_waves==6 and win.best_lives==8 and win.fastest_full_win_ticks>0)
	l.wave_button.pressed.emit();await process_frame;assert(l.battle==null)
	l.heroic_button.pressed.emit();l.play_button.pressed.emit();await process_frame;assert(l.battle.heroic)
	scene.handle_native_back();await process_frame;assert(is_instance_valid(l.leave_dialog))
	scene.handle_native_back();await process_frame;assert(not is_instance_valid(l.leave_dialog) and not l.paused)
	var heroic:=l.battle;assert(not l.records.record_crown(heroic))
	l.wave_button.pressed.emit()
	for i in range(6000):
		l.advance(.25)
		if heroic.phase!="wave":break
	assert(is_instance_valid(l.debrief) and l.debrief.headline.text=="DEFEAT")
	assert(heroic.phase=="lost" and l.record_saved and not l.records.record_crown(heroic))
	var loss:=l.records.get_record("crown:heroic");assert(loss.plays==1 and loss.wins==0 and loss.last=="loss" and loss.best_waves==0)
	var fresh:=SiegeCustomRecords.new("user://crown-restored.json");assert(fresh.import_backup(l.records.export_backup()).ok and fresh.get_record("crown:story")==win and fresh.get_record("crown:heroic")==loss)
	var invalid:=fresh.records.duplicate(true);invalid["crown:heroic"].best_lives=6;assert(not SiegeCustomRecords.valid({"schema":1,"records":invalid}))
	l.request_back();await process_frame;assert(find_button(scene,"CROWNBREAKER SANCTUM").text.contains("Best 6/6"))
	find_button(scene,"PERSONAL BESTS").pressed.emit();await process_frame;assert(scene.custom_journal.row_labels.size()==2 and scene.custom_journal.caption("crown:heroic")=="CROWNBREAKER • HEROIC")
	assert(scene.campaign.export_backup()==original)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_CROWN_LOBBY PASS seventh native card fits, real touch paid formation, six actual boss victories, reward, upgrades, move and spell, pause and Back, campaign unchanged")
	quit()
