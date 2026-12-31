extends SceneTree
func _initialize()->void:call_deferred("run")
func command(m:SiegeVanguardMatch,seat:int,op:String,args:Dictionary={})->Dictionary:
	var p:Dictionary={"op":op,"seq":m.next_seq[seat]};p.merge(args);return m.submit(seat,p)
func play(data:Dictionary,n:int)->void:
	var p:=SiegeVanguardPractice.new(data,n);var m:=p.game
	var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.set_process(false);l.party_size=n;l.practice=p;l.open_battle_ui(SiegeVanguardProjection.geometry(m.boards[0]),"THREAT TEST");await process_frame
	l.set_process(false);var a:=l.arena;var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(l.threat_label.text=="GATES CLEAR" and view.encloses(l.threat_label.get_global_rect()) and view.encloses(a.get_global_rect()))
	for seat in range(n*2):
		for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:assert(command(m,seat,"recruit",{"slot":pair[0],"kind":pair[1]}).ok)
		assert(command(m,seat,"worker").ok and command(m,seat,"ready").ok)
	m.advance_tick()
	for i in range(10000):
		m.advance_tick()
		if m.phase=="build":break
	assert(m.phase=="build" and m.boards[0].wave==1 and m.embers[n]==110)
	l.refresh();assert(l.threat_label.text=="GATES CLEAR")
	var gold:=m.boards[0].seat_gold[0]
	assert(command(m,n,"send",{"kind":"armor","gate":n-1}).ok)
	l.refresh()
	assert(l.threat_label.text=="RAID W2 • G%d+1"%n and a.raid_queued_lanes[n-1]==1)
	var marks:=a.queued_raid_markers();assert(marks.size()==1 and marks[0].lane==n-1 and marks[0].count==1)
	assert(m.boards[0].seat_gold[0]==gold and not l.current_frame().has("rival_embers"))
	for seat in range(n*2):assert(command(m,seat,"ready").ok)
	m.advance_tick();var live:=false
	for i in range(10000):
		m.advance_tick();l.refresh()
		if a.raid_live_lanes[n-1]>0:
			live=true;assert(l.threat_label.text.contains("RAID LIVE • G%d×1"%n) and a.queued_raid_markers().is_empty())
		if m.phase!="wave":break
	assert(live and m.phase=="build" and l.threat_label.text=="GATES CLEAR")
	for seat in range(n*2):assert(command(m,seat,"ready").ok)
	m.advance_tick();var boss:=false
	for i in range(14000):
		m.advance_tick();l.refresh()
		if a.active_boss_count>0:
			boss=true;assert(l.threat_label.text.contains("BOSS • G"))
		if m.phase!="wave":break
	assert(boss and m.phase=="build" and l.threat_label.text=="GATES CLEAR")
	l.queue_free();await process_frame
	print("VANGUARD_REAL_GATE_THREATS ",n," actual paid gate raid and Sovereign wave; clear after true defeat")
func shrine_test(data:Dictionary)->void:
	var p:=SiegeVanguardPractice.new(data,1);var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.set_process(false);l.size=Vector2(720,1280)
	l.practice=p;l.open_battle_ui(SiegeVanguardProjection.geometry(p.game.boards[0]),"THREAT TEST")
	for seat in range(2):assert(command(p.game,seat,"ready").ok)
	p.game.advance_tick();var seen:=false
	for tick in range(10000):
		p.game.advance_tick();l.refresh()
		if l.arena.shrine_threat_count>0:
			seen=true;assert(l.threat_label.text.contains("SHRINE THREAT ×"))
			assert(l.arena.state.enemies.any(func(e):return l.arena.enemy_near_shrine(e)))
		if p.game.phase!="wave":break
	assert(seen and p.game.boards[0].lives<10)
	l.queue_free();await process_frame
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	await play(data,1);await play(data,4);await shrine_test(data)
	print("NATIVE_VANGUARD_THREAT PASS true queued and live raid, boss and shrine warning, no rival wallet, zero spending")
	quit()
