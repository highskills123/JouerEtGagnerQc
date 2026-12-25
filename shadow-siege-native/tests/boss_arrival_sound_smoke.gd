extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var audio=scene.combat_audio
	assert(b.begin_wave());b.spawn("scout");assert(not audio.players.has("boss"))
	b.spawn("boss");assert(b.boss_arrivals.size()==1 and audio.players.has("boss"))
	var voice:AudioStreamPlayer=audio.players.boss
	assert(voice.stream.get_length()>.4 and voice.stream.get_length()<.5 and voice.max_polyphony==1)
	var count:int=audio.played_total
	audio.last_played["boss"]=Time.get_ticks_msec();b.spawn("sphinx")
	assert(b.boss_arrivals.size()==2 and audio.played_total==count)
	audio.set_enabled(false);b.spawn("monarch")
	assert(b.boss_arrivals.size()==3 and audio.played_total==count)
	for e in b.enemies:assert(e.hp==e.max_hp)
	audio.stop_all();scene.queue_free();await process_frame;await create_timer(.5).timeout
	print("NATIVE_BOSS_ARRIVAL_SOUND PASS actual boss spawn cue, 400ms limit, one voice and mute, no real damage")
	quit()
