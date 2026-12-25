extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var audio=scene.combat_audio
	assert(scene.sound_enabled and audio.enabled and audio.played_total==0)
	assert(b.move_hero(Vector2i(b.path[0])) and b.begin_wave())
	for i in range(160):
		b.step(.025)
		if audio.played_total>0:break
	assert(audio.played_total>0 and audio.players.has("blade"))
	var stream:AudioStreamWAV=audio.players.blade.stream
	assert(stream.get_length()>.1 and stream.get_length()<.4)
	var count:int=audio.played_total
	# Muting is a real control, stored in the existing compatible preferences.
	scene.show_options_menu();scene.sound_option.pressed.emit()
	assert(not scene.sound_enabled and not audio.enabled)
	b.add_fx(Vector2.ONE,Vector2.ONE,Color.WHITE,"shield_break",.2)
	assert(audio.played_total==count)
	var saved=JSON.parse_string(FileAccess.get_file_as_string(scene.ADVENTURE_PREFS))
	assert(saved.schema==1 and saved.sound_enabled==false)
	scene.sound_option.pressed.emit();assert(scene.sound_enabled and audio.enabled)
	b.add_fx(Vector2.ONE,Vector2.ONE,Color.WHITE,"shield_break",.2)
	assert(audio.played_total==count+1 and audio.players.has("shield"))
	audio.last_played["shield"]=Time.get_ticks_msec()
	audio.play_event("shield_break");assert(audio.played_total==count+1)
	for path in audio.STREAM_PATHS.values():
		var sample:AudioStreamWAV=load(path);assert(sample.get_length()>.08 and sample.get_length()<.4)
	audio.stop_all()
	scene.show_menu()
	scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_COMBAT_SOUND PASS real strike event, original short samples, rate bound, mute and preference persistence")
	quit()
