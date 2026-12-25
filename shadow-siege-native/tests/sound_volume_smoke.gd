extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var audio=scene.combat_audio
	assert(is_equal_approx(scene.sound_volume,.65) and is_equal_approx(audio.volume,.65))
	scene.show_options_menu()
	assert(scene.sound_slider.value==65.0 and scene.sound_slider.editable)
	scene.sound_slider.value=25.0
	assert(is_equal_approx(scene.sound_volume,.25) and is_equal_approx(audio.volume,.25))
	assert(audio.gain_db("blade")< -20.0)
	audio.play_event("sword_impact");assert(audio.players.has("blade"))
	assert(is_equal_approx(audio.players.blade.volume_db,audio.gain_db("blade")))
	scene.sound_slider.value=0.0
	var count:int=audio.played_total
	audio.play_event("shield_break");assert(audio.played_total==count)
	scene.sound_slider.value=80.0
	assert(is_equal_approx(audio.volume,.8))
	scene.sound_option.pressed.emit();assert(not scene.sound_slider.editable and not audio.enabled)
	var saved=JSON.parse_string(FileAccess.get_file_as_string(scene.ADVENTURE_PREFS))
	assert(saved.schema==1 and saved.sound_enabled==false and is_equal_approx(saved.sound_volume,.8))
	var fresh=load("res://main.tscn").instantiate();root.add_child(fresh);await process_frame
	assert(not fresh.sound_enabled and is_equal_approx(fresh.sound_volume,.8) and is_equal_approx(fresh.combat_audio.volume,.8))
	scene.combat_audio.stop_all();scene.queue_free();fresh.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_SOUND_VOLUME PASS actual slider control, 0 silent, live gain, mute and restart persistence")
	quit()
