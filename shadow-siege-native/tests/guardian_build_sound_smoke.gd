extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var audio=scene.combat_audio;var initial:int=b.gold
	assert(not b.place(Vector2i(b.path[0]),"blade") and audio.played_total==0)
	assert(b.place(Vector2i(1,3),"blade") and b.gold==initial-70 and audio.players.has("place"))
	var count:int=audio.played_total
	assert(not b.place(Vector2i(1,3),"blade") and audio.played_total==count)
	var cost:int=b.upgrade_price(Vector2i(1,3));assert(cost>0 and b.upgrade(Vector2i(1,3)))
	assert(b.gold==initial-70-cost and b.tower_at(Vector2i(1,3)).level==2 and audio.players.has("upgrade"))
	count=audio.played_total
	assert(not b.upgrade(Vector2i(0,0)) and audio.played_total==count)
	audio.set_enabled(false);b.gold=1000
	assert(b.place(Vector2i(2,3),"spirit") and audio.played_total==count)
	audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_GUARDIAN_BUILD_SOUND PASS actual gold deductions and upgrade, no failed action cues, existing mute")
	quit()
