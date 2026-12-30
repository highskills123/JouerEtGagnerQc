extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeSharedMatch.new(data,2);var b:=m.boards[0]
	var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(680,680);await process_frame
	var heard:Array[String]=[];a.combat_sound_requested.connect(func(kind):heard.append(kind))
	assert(a.setup(SiegeSharedProjection.geometry(b)) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and heard.is_empty())
	var cell:=Vector2i(1,b.shrine.y-1);assert(b.can_build_for(0,cell) and b.place_for(0,cell,"spirit"))
	assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and heard==["guardian_place"])
	assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and heard.size()==1)
	assert(b.upgrade_for(0,cell) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and heard==["guardian_place","guardian_upgrade"])
	for seat in range(4):m.ready[seat]=true
	m.advance_tick();assert(m.phase=="wave")
	b.queue.clear();b.spawn("sovereign",0);assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and heard.has("boss_arrival"))
	var heard_arrival:=heard.count("boss_arrival");assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and heard.count("boss_arrival")==heard_arrival)
	for i in range(240):
		m.advance_tick();assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		if heard.has("arrow_impact"):break
	assert(heard.has("arrow_impact"))
	var n:=heard.size();assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and heard.size()==n)
	a.queue_free();await process_frame
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_shared_lobby(true);await process_frame;var l:SiegeSharedLobby=scene.shared_lobby
	assert(l.audio_bus==scene.combat_audio);l.two_button.pressed.emit();await process_frame
	assert(l.arena.combat_sound_requested.is_connected(scene.combat_audio.play_event))
	var bus:Node=scene.combat_audio;bus.set_enabled(false);var prior:int=bus.played_total
	var p:=Vector2i(1,l.arena.shrine.y-1);l.on_cell(p);assert(bus.played_total==prior)
	bus.stop_all();scene.queue_free();await process_frame
	print("NATIVE_SHARED_COMBAT_SOUND PASS genuine same-team paid/upgrade/arrival/arrow events, identical accepted frame silent, existing disabled audio honoured")
	quit()
