extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var audio=scene.combat_audio
	assert(b.begin_wave())
	b.spawn("boss");var boss:Dictionary=b.enemies[-1]
	assert(not audio.players.has("boss_defeat"))
	b.hit(boss,100000,1.0,true);assert(not audio.players.has("boss_defeat"))
	b.step(.025)
	assert(audio.players.has("boss_defeat") and audio.players.boss_defeat.stream.get_length()>.45)
	assert(b.defeat_fx.any(func(fx):return fx.id==boss.id and fx.boss))
	assert(not b.enemies.any(func(e):return e.id==boss.id))
	audio.last_played.erase("boss_defeat")
	b.spawn("scout");var scout:Dictionary=b.enemies[-1]
	b.hit(scout,100000,1.0,true);b.step(.025)
	assert(not audio.last_played.has("boss_defeat"))
	audio.set_enabled(false)
	b.spawn("sphinx");var muted:Dictionary=b.enemies[-1]
	b.hit(muted,100000,1.0,true);var prior:int=audio.played_total;b.step(.025)
	assert(audio.played_total==prior and b.defeat_fx.any(func(fx):return fx.id==muted.id and fx.boss))
	audio.stop_all();scene.queue_free();await process_frame;await create_timer(.55).timeout
	print("NATIVE_BOSS_DEFEAT_SOUND PASS actual boss removal and painted defeat event, bounded original debris impact, no normal foe cue, mute preserved")
	quit()
