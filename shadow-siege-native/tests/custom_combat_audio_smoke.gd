extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var bus:Node=scene.combat_audio;bus.set_enabled(true);bus.set_volume(.65)
	scene.show_crownbreaker();await process_frame;var l:SiegeCrownbreakerLobby=scene.crownbreaker_lobby;l.start_battle();await process_frame
	assert(l.audio_bus==bus and l.battle.combat_sound.is_connected(bus.play_event))
	var before:int=bus.played_total;l.select_cell(l.recommended_cell());l.build_button.pressed.emit()
	assert(bus.played_total==before+1 and bus.players.has("place"))
	var b:=l.battle;assert(b.begin_wave());b.queue.clear();b.spawn("tempest")
	assert(bus.players.has("boss") and bus.played_total>before)
	var muted:int=bus.played_total;bus.set_enabled(false);b.spawn("sovereign");assert(bus.played_total==muted)
	assert(not bus.players.boss.playing)
	scene.show_abyssal();await process_frame;var abyss:SiegeAbyssalLobby=scene.abyssal_lobby;abyss.start_battle();await process_frame
	assert(abyss.audio_bus==bus and abyss.battle.combat_sound.is_connected(bus.play_event))
	abyss.select_cell(abyss.recommended_cell());abyss.build_button.pressed.emit();assert(bus.played_total==muted)
	bus.set_enabled(true);bus.set_volume(0.0)
	abyss.battle.begin_wave();abyss.battle.spawn("tempest");assert(bus.played_total==muted)
	scene.show_maze_lobby();await process_frame;assert(scene.maze_lobby.audio_bus==bus)
	scene.show_rune_draft();await process_frame;assert(scene.rune_draft_lobby.audio_bus==bus)
	scene.show_hero_defense();await process_frame;assert(scene.hero_defense_lobby.audio_bus==bus)
	bus.stop_all();scene.queue_free();await process_frame
	print("NATIVE_CUSTOM_COMBAT_AUDIO PASS actual Crown paid guardian and boss arrival SFX through existing shared sound bus, mute and zero-volume honoured across modes")
	quit()
