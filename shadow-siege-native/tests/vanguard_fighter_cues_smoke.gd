extends SceneTree
func _initialize()->void:call_deferred("run")
func cmd(m:SiegeVanguardMatch,op:String,args:Dictionary={})->Dictionary:
	var packet:Dictionary={"op":op,"seq":m.next_seq[0]};packet.merge(args);return m.submit(0,packet)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.variant_buttons[SiegeVanguardBoard.PORTRAIT_DUEL].pressed.emit();l.play_button.pressed.emit();l.set_process(false);await process_frame;await process_frame
	var a:=l.arena;var actors:=a.actors as SiegeVanguardActors;var m:=l.practice.game
	assert(actors.summon_bursts.is_empty() and actors.upgrade_bursts.is_empty())
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280));assert(view.encloses(l.role_detail_label.get_global_rect()) and view.encloses(l.ready_button.get_global_rect()))
	for role in SiegeVanguardBoard.ROLES:
		l.roster_buttons[role].pressed.emit()
		assert(l.role_detail_label.text.contains(role.to_upper()) and l.role_detail_label.text.contains(str(int(SiegeVanguardBoard.ROLES[role].hp))) and l.roster_buttons[role].get_theme_constant("icon_max_width")==58)
	l.roster_buttons.bulwark.pressed.emit();var p:Array=a.geometry.routes[0][6];a.cell_pressed.emit(Vector2i(int(p[0]),int(p[1])));l.recruit_button.pressed.emit()
	var row:Dictionary=l.current_frame().fighters[0];var id:=int(row.id)
	assert(l.current_frame().gold==445 and actors.summon_bursts.has(id) and not actors.summon_burst_view(id).is_empty())
	var metrics:=actors.fighter_metrics(row)
	assert(is_equal_approx(float(metrics.body),a.tile*1.82) and is_equal_approx(float(metrics.center.y)+float(metrics.body)*(450.0/512.0-.5),float(metrics.ground.y)))
	assert(l.role_detail_label.text=="BULWARK • TIER 1 • 450/450 HP")
	var now:int=actors.summon_bursts[id].start;l.refresh();assert(actors.summon_bursts[id].start==now)
	l.forge_button.pressed.emit();assert(l.current_frame().gold==259 and actors.upgrade_bursts.has(id) and not actors.summon_bursts.has(id))
	assert(l.role_detail_label.text.contains("TIER 2") and l.role_detail_label.text.contains("720/720 HP"))
	for i in range(45):m.advance_tick();l.refresh()
	assert(actors.upgrade_bursts.is_empty())
	l.release_button.pressed.emit();assert(l.current_frame().vanguard.owned==0 and actors.summon_bursts.is_empty() and actors.upgrade_bursts.is_empty())
	# Reconnect-sized projection gap with a real paid recruit does not replay.
	for i in range(30):m.advance_tick()
	assert(cmd(m,"recruit",{"slot":8,"kind":"ranger"}).ok);l.refresh()
	assert(actors.summon_bursts.is_empty() and actors.upgrade_bursts.is_empty())
	l.queue_free();await process_frame
	print("NATIVE_VANGUARD_FIGHTER_CUES PASS larger portrait foot-aligned sprites, true role stats, actual paid summon/forge cues and no stale replay")
	quit()
