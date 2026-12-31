extends SceneTree
var events:Array[String]=[]
func _initialize()->void:call_deferred("run")
func command(m:SiegeVanguardMatch,seat:int,op:String,args:Dictionary={})->Dictionary:
	var p:Dictionary={"op":op,"seq":m.next_seq[seat]};p.merge(args);return m.submit(seat,p)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var m:=SiegeVanguardMatch.new(data,4)
	var board:=m.boards[0] as SiegeVanguardBoard;var a:=SiegeVanguardArena.new();root.add_child(a);a.size=Vector2(720,840)
	a.combat_sound_requested.connect(func(kind):events.append(kind));assert(a.setup_vanguard(SiegeVanguardProjection.geometry(board)))
	var prior:=SiegeVanguardProjection.snapshot(m,0);assert(a.apply_vanguard(prior) and events.is_empty())
	assert(command(m,1,"recruit",{"slot":6,"kind":"bulwark"}).ok);assert(a.apply_vanguard(SiegeVanguardProjection.snapshot(m,0)) and events.is_empty())
	assert(command(m,0,"recruit",{"slot":6,"kind":"bulwark"}).ok)
	var current:=SiegeVanguardProjection.snapshot(m,0);assert(a.apply_vanguard(current) and events==["guardian_place"])
	events.clear();assert(a.apply_vanguard(current) and events.is_empty())
	assert(command(m,0,"forge",{"slot":6}).ok);assert(a.apply_vanguard(SiegeVanguardProjection.snapshot(m,0)) and events==["guardian_upgrade"]);events.clear()
	for seat in range(8):
		for pair in [[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
			var b:=m.boards[m.team_of(seat)] as SiegeVanguardBoard
			if b.seat_gold[seat%4]>=int(SiegeVanguardBoard.ROLES[pair[1]].cost):assert(command(m,seat,"recruit",{"slot":pair[0],"kind":pair[1]}).ok)
		m.advance_tick()
		assert(command(m,seat,"ready").ok)
	m.advance_tick()
	for i in range(4000):
		m.advance_tick();var frame:=SiegeVanguardProjection.snapshot(m,0)
		assert(a.apply_vanguard(frame))
		if events.has("sword_impact") and events.has("arrow_impact") and events.has("ice_impact"):
			assert(SiegeVanguardCombatSound.events(frame,frame).is_empty())
			var late:=frame.duplicate(true);late.tick=int(frame.tick)+30
			assert(SiegeVanguardCombatSound.events(frame,late).is_empty())
			break
	assert(events.has("sword_impact") and events.has("arrow_impact") and events.has("ice_impact") and board.ranged_impacts>0)
	var bus:Node=load("res://scripts/combat_audio.gd").new();root.add_child(bus)
	for kind in ["sword_impact","arrow_impact","ice_impact"]:bus.play_event(kind)
	assert(bus.players.has("blade") and bus.players.has("arrow") and bus.players.has("spell") and bus.played_total==3)
	bus.set_enabled(false);bus.play_event("shield_break");assert(bus.played_total==3 and not bus.players.has("shield"))
	bus.queue_free();a.queue_free();await process_frame
	print("NATIVE_VANGUARD_COMBAT_SOUND PASS actual own paid recruit/forge, blade/arrow/arcane impacts, mute, no duplicate or old reconnect sounds")
	quit()
