extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func touch(l:SiegeElementalCovenantLobby,p:Vector2i)->void:
	var finger:=InputEventScreenTouch.new();finger.index=0;finger.position=l.arena.point(Vector2(p));finger.pressed=true;l.arena._gui_input(finger);finger.pressed=false;l.arena._gui_input(finger)
func buy(l:SiegeElementalCovenantLobby,id:String)->bool:
	var b:=l.battle
	if b.gold<int(b.data.towers[id].cost) or b.towers.size()>=b.guardian_capacity:return false
	l.roster_buttons[id].pressed.emit();var p:=l.recommended_cell()
	if p.x<0:return false
	touch(l,p);assert(not l.build_button.disabled);l.build_button.pressed.emit();return not b.tower_at(p).is_empty()
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var original:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	var card:=find_button(scene,"ELEMENTAL COVENANT");assert(card!=null and scene.get_viewport_rect().encloses(card.get_global_rect()))
	card.pressed.emit();await process_frame;await process_frame
	var l:SiegeElementalCovenantLobby=scene.elemental_lobby
	assert(l.school_buttons.size()==4 and l.hero_buttons.size()==7 and scene.get_viewport_rect().encloses(l.play_button.get_global_rect()))
	l.school_buttons["frost"].pressed.emit();assert(l.school_detail.text.contains("Frost Mage"))
	l.hero_buttons["yuki"].pressed.emit();l.story_button.pressed.emit();l.play_button.pressed.emit();await process_frame;await process_frame
	var b:=l.battle;assert(b.schools==["frost"] and l.roster_buttons.size()==5 and not l.roster_buttons.has("flame"))
	for control in [l.build_button,l.wave_button,l.spell_button,l.move_button,l.roster_next,l.roster_prev,l.priority_button]:
		assert(scene.get_viewport_rect().encloses(control.get_global_rect()),control.text)
	for id in ["spirit","spirit","frost","blade"]:buy(l,id)
	var spells:=0;var moves:=0;var saw_ward_hud:=false
	for w in range(1,11):
		if w==5:
			assert(l.school_row.visible and l.wave_button.disabled and l.school_buttons.size()==3 and not l.school_buttons.has("frost"))
			l.school_buttons["ember"].pressed.emit();assert(b.schools==["frost","ember"] and b.hybrid()=="bell" and l.roster_buttons.size()==10 and l.roster_buttons.has("cinderfrost") and not l.school_row.visible and not l.wave_button.disabled)
			l.roster_buttons["cinderfrost"].pressed.emit();assert(l.notice.text.contains("+65%") and l.notice.text.contains("burning AND chilled"))
		if w>1:
			var kit:Array=["spirit","frost"]
			if w>=5:kit.append_array(["flame","nova","bell"])
			if w==5:kit.push_front("cinderfrost")
			for id in kit:buy(l,id)
			if w>=5 and not b.towers.any(func(t):return t.type=="cinderfrost"):buy(l,"cinderfrost")
			for t in b.towers:
				var price:=b.upgrade_price_for_tower(t)
				if price>0 and b.gold>=price:
					touch(l,t.cell);assert(not l.upgrade_button.disabled);l.upgrade_button.pressed.emit()
		assert(not l.wave_button.disabled);l.wave_button.pressed.emit()
		for i in range(6000):
			if not b.enemies.is_empty():
				var n:=0;var live_boss:=false
				for e in b.enemies:
					if e.type=="concordance" and e.get("concordance_ward",false) and e.hp>0:n+=1
					if e.type in b.BOSS_TYPES and e.hp>0:live_boss=true
				if n>0 and not live_boss:
					assert(l.intel.text.contains("%d GOLEM WARD"%n));saw_ward_hud=true
				var target:Dictionary=b.enemies[0]
				for e in b.enemies:
					if e.type in b.BOSS_TYPES and e.hp>0:target=e;break
					if b.threat_progress(e)>b.threat_progress(target):target=e
				var p:=Vector2i(b.point(target).round())
				if not l.move_button.disabled and b.hero_cell.distance_to(Vector2(p))>1.0:
					l.move_button.pressed.emit();touch(l,p)
					if b.hero_cell==Vector2(p):moves+=1
				if not l.spell_button.disabled:
					l.spell_button.pressed.emit();touch(l,p)
					if b.skill_cd>0:spells+=1
			l.advance(.15)
			if b.phase!="wave":break
		print("COVENANT UI REAL ",w," ",b.phase," ",b.lives," links ",b.resonance_count)
		assert(b.phase in ["build","won"])
	assert(b.phase=="won" and moves>0 and spells>0 and b.resonance_count>0 and l.wave_button.text=="PLAY AGAIN")
	assert(b.towers.any(func(t):return t.type=="cinderfrost") and b.cinderfrost_synergy_hits>0 and b.concordance_wards_broken>0 and saw_ward_hud)
	print("COVENANT REAL HYBRID BOOSTS ",b.cinderfrost_synergy_hits)
	await process_frame;await process_frame
	assert(l.arena.get_global_rect().encloses((l.debrief.get_child(0) as Control).get_global_rect()) and scene.get_viewport_rect().encloses(l.wave_button.get_global_rect()))
	assert(is_instance_valid(l.debrief) and l.debrief.headline.text=="VICTORY" and l.debrief.detail.text.contains("%d LINKS"%b.resonance_count))
	assert(l.debrief.result_text.contains("SHADOW SIEGE • VICTORY") and l.debrief.result_text.contains(str(b.max_lives)+" SHRINE"))
	l.debrief.copy_button.pressed.emit();assert(l.debrief.copy_button.text=="COPIED")
	assert(l.record_saved and b.custom_recorded and not l.records.record_covenant(b))
	var win:=l.records.get_record("covenant:story")
	assert(win.plays==1 and win.wins==1 and win.best_waves==10 and win.best_lives==12 and win.best_links==b.resonance_count)
	l.wave_button.pressed.emit();await process_frame;l.heroic_button.pressed.emit();l.play_button.pressed.emit();await process_frame
	assert(l.battle.heroic and not l.records.record_covenant(l.battle))
	for w in range(1,5):
		l.wave_button.pressed.emit()
		for i in range(6000):
			l.advance(.25)
			if l.battle.phase!="wave":break
		if l.battle.phase=="lost":break
	assert(is_instance_valid(l.debrief) and l.debrief.headline.text=="DEFEAT")
	assert(l.battle.phase=="lost" and l.record_saved)
	var loss:=l.records.get_record("covenant:heroic");assert(loss.plays==1 and loss.wins==0 and loss.best_links==0)
	var store:=SiegeCustomRecords.new("user://covenant-restored.json");assert(store.import_backup(l.records.export_backup()).ok and store.get_record("covenant:story")==win and store.get_record("covenant:heroic")==loss)
	var bad:=store.records.duplicate(true);bad["covenant:heroic"].best_links=-1;assert(not SiegeCustomRecords.valid({"schema":1,"records":bad}))
	l.request_back();await process_frame;assert(find_button(scene,"ELEMENTAL COVENANT").text.contains("Best 10/10"))
	find_button(scene,"PERSONAL BESTS").pressed.emit();await process_frame;assert(scene.custom_journal.row_labels.any(func(row):return row.text.contains("Most links: "+str(win.best_links))))
	assert(scene.campaign.export_backup()==original)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_COVENANT_LOBBY PASS real eighth mode, actual permanent school and hybrid unlock, paid touch, 10/10 actual waves and true resonance, no campaign change")
	quit()
