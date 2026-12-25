extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.home_modes.pressed.emit();await process_frame;scene.home_survival.pressed.emit();await process_frame;await process_frame
	var b=scene.battle;scene.field.set_process(false)
	assert(not scene.wave_reward_toast.visible and scene.wave_reward_toast.mouse_filter==Control.MOUSE_FILTER_IGNORE)
	assert(b.place(Vector2i(1,1),"blade") and b.place(Vector2i(2,1),"spirit") and b.place(Vector2i(3,1),"frost"))
	var before:int=b.gold;var bounty:=0
	for kind in b.wave_queue(1):bounty+=int(b.data.enemies[kind].bounty)
	assert(b.begin_wave() and not scene.wave_reward_toast.visible)
	for i in range(6000):
		b.step(.05)
		if b.phase!="wave":break
	assert(b.phase=="build" and b.wave==1 and b.lives==15 and b.gold==before+bounty+29)
	assert(scene.wave_reward_toast.visible and scene.wave_reward_label.text=="WAVE 1 CLEARED  •  +29 G")
	var stable:int=b.gold
	scene.show_wave_reward(1);assert(b.gold==stable)
	assert(b.begin_wave() and not scene.wave_reward_toast.visible)
	scene.show_wave_reward(2);assert(not scene.wave_reward_toast.visible)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.45).timeout
	print("NATIVE_REAL_WAVE_REWARD_TOAST PASS genuine Survival wave, exact actual gold bonus, no duplicate grant and hides on next real wave")
	quit()
