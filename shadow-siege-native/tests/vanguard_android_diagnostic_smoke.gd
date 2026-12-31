extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeVanguardLobby.new()
	l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.variant_buttons[SiegeVanguardBoard.PORTRAIT_DUEL].pressed.emit()
	l.play_button.pressed.emit();l.set_process(false);await process_frame;await process_frame
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"vanguard"]]:
		l.roster_buttons[pair[1]].pressed.emit()
		var cell:Array=l.arena.geometry.routes[0][pair[0]]
		l.arena.cell_pressed.emit(Vector2i(int(cell[0]),int(cell[1])));l.recruit_button.pressed.emit()
	l.roster_page_button.pressed.emit();await process_frame;await process_frame
	var cell:Array=l.arena.geometry.routes[0][7]
	l.arena.cell_pressed.emit(Vector2i(int(cell[0]),int(cell[1])));l.recruit_button.pressed.emit();l.worker_button.pressed.emit()
	await process_frame;await process_frame
	var before:=l.roster_touch_target()
	assert(before.wave==0 and before.gold==0 and before.owned==4 and before.page==1)
	assert(before.center==l.roster_page_button.get_global_rect().get_center())
	l.ready_button.pressed.emit()
	for i in range(10000):
		l.advance(1.0/30.0)
		if l.current_frame().phase=="wave":assert(l.roster_touch_target().is_empty())
		if l.practice.game.phase=="build" and l.current_frame().wave==1:break
	await process_frame;await process_frame
	var after:=l.roster_touch_target()
	assert(after.wave==1 and after.gold>0 and after.owned==4 and after.page==1)
	assert(l.current_frame().vanguard.embers==110 and after.center==l.roster_page_button.get_global_rect().get_center() and after.center!=before.center)
	l.roster_page_button.pressed.emit();await process_frame;await process_frame
	assert(l.roster_touch_target().page==0 and l.selected_role=="vanguard" and l.current_frame().wave==1 and l.current_frame().phase=="build")
	# Exact original seven-monster guide after the real first clear exceeds
	# the Android Godot single-line log budget. Keep the full rendered text.
	l.show_raid_guide();await process_frame
	var guide:=l.raid_guide_dialog.dialog_text
	assert(guide.to_utf8_buffer().size()>925 and guide.contains("ONI • 110E") and guide.contains("SHAMAN • 185E") and guide.contains("READY • 0 E left • 16G/clear after"))
	for line in SiegeVanguardLobby.diagnostic_json_parts("RAID_GUIDE",{"text":guide},8):print(line)
	l.raid_guide_tab.pressed.emit();await process_frame
	var defense:=l.raid_guide_dialog.dialog_text
	assert(defense.contains("BASE WAVE 2/6") and defense.contains("5 enemies per gate") and defense.contains("1 × ONI") and defense.contains("1 × SHAMAN"))
	var defense_parts:=SiegeVanguardLobby.diagnostic_json_parts("DEFENSE",{"text":defense},10)
	assert(defense_parts.size()>1)
	for line in defense_parts:print(line)
	l.raid_guide_tab.pressed.emit();await process_frame
	assert(l.raid_guide_dialog.dialog_text==guide and not l.defense_guide_open)
	l.request_back()
	assert(l.current_frame().vanguard.embers==110 and l.practice.game.send_receipts.is_empty())
	for i in range(30000):
		if l.practice.game.finished:break
		if l.current_frame().phase=="build":l.ready_button.pressed.emit()
		l.advance(1.0/30.0)
	assert(l.practice.game.finished)
	l.show_debrief();await process_frame
	var debrief:=l.debrief_dialog.dialog_text
	assert(debrief.contains("SHADOW SIEGE") and debrief.contains("Active battle") and debrief.contains("UNRANKED • NO RP"))
	for line in SiegeVanguardLobby.diagnostic_json_parts("DEBRIEF",{"text":debrief},9):print(line)
	# Model Android's delayed clipboard readback with the real terminal
	# summary. No second write, no confirmation of stale text.
	var writes:Array[String]=[]
	var reads:Array[int]=[0]
	var write:=func(value:String):writes.append(value)
	var delayed:=func():
		reads[0]+=1
		return writes[0] if reads[0]>=4 else "previous clipboard"
	l.copy_debrief_result(write,delayed,.02,6)
	assert(l.debrief_copy_button.disabled and l.debrief_copy_button.text=="COPYING..." and writes==[debrief])
	for i in range(30):
		if not l.debrief_copy_button.disabled:break
		await create_timer(.02).timeout
	assert(l.debrief_copy_button.text=="COPIED" and reads[0]==4 and writes==[debrief])
	l.copy_debrief_result(write,func():return "different text",.02,3)
	for i in range(30):
		if not l.debrief_copy_button.disabled:break
		await create_timer(.02).timeout
	assert(l.debrief_copy_button.text=="RETRY COPY" and writes==[debrief,debrief])
	l.copy_debrief_result(write,func():return "not ready",.02,6)
	l.request_back();assert(not l.debrief_dialog.visible)
	l.show_debrief();await process_frame
	await create_timer(.15).timeout
	assert(l.debrief_copy_button.text=="COPY RESULT" and not l.debrief_copy_button.disabled and writes==[debrief,debrief,debrief])

	# Exact bounded payload encoding with the full 30-row display and Unicode.
	var rows:Array=[]
	for i in range(30):rows.append({"name":"Éclaireur 影 %d"%i,"position":i+1,"rating":1400-i,"tier":"SILVER","wins":25,"losses":5,"draws":1,"size":4})
	var payload:Dictionary={"event":"vanguard_ranked_standings","size":4,"profile":rows[0],"rows":rows,"history":[],"standing":{"position":1,"population":30,"played":31,"streak":3,"remaining":100}}
	var parts:=SiegeVanguardNetworkLobby.ladder_diagnostic_parts(payload,7)
	assert(parts.size()>5)
	var assembled:=""
	for i in range(parts.size()-1):
		var line:=parts[i]
		assert(line.to_utf8_buffer().size()<512 and line.begins_with("SS_NATIVE_VANGUARD_LADDER_PART 7 %d %d "%[i,parts.size()-1]))
		assembled+=line.get_slice(" ",4)
	assert(parts[-1]=="SS_NATIVE_VANGUARD_LADDER_END 7 %d"%[parts.size()-1])
	assert(Marshalls.base64_to_raw(assembled).get_string_from_utf8()==JSON.stringify(payload))
	for line in parts:print(line)
	l.queue_free();await process_frame
	print("VANGUARD_ANDROID_DIAGNOSTIC PASS real first clear, changed settled roster target and unchanged resources on return; full 30-row Unicode payload bounded and lossless")
	quit()
