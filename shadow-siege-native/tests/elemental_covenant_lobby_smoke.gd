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
	var spells:=0;var moves:=0
	for w in range(1,11):
		if w==5:
			assert(l.school_row.visible and l.wave_button.disabled and l.school_buttons.size()==3 and not l.school_buttons.has("frost"))
			l.school_buttons["ember"].pressed.emit();assert(b.schools==["frost","ember"] and b.hybrid()=="bell" and l.roster_buttons.size()==9 and not l.school_row.visible and not l.wave_button.disabled)
		if w>1:
			var kit:Array=["spirit","frost"]
			if w>=5:kit.append_array(["flame","nova","bell"])
			for id in kit:buy(l,id)
			for t in b.towers:
				var price:=b.upgrade_price_for_tower(t)
				if price>0 and b.gold>=price:
					touch(l,t.cell);assert(not l.upgrade_button.disabled);l.upgrade_button.pressed.emit()
		assert(not l.wave_button.disabled);l.wave_button.pressed.emit()
		for i in range(6000):
			if not b.enemies.is_empty():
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
	assert(scene.campaign.export_backup()==original)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_COVENANT_LOBBY PASS real eighth mode, actual permanent school and hybrid unlock, paid touch, 10/10 actual waves and true resonance, no campaign change")
	quit()
