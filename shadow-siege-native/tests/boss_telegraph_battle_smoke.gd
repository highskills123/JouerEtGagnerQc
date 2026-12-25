extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	scene.start(29,true);await process_frame
	var b=scene.battle
	assert(b.sell(Vector2i(2,2)) and b.place(Vector2i(2,4),"spirit") and b.begin_wave())
	var shown:=false;var completed:=false
	for k in range(8000):
		b.step(0.05)
		for e in b.enemies:
			if e.type=="sphinx" and e.sphinx_charge>0.5:
				scene.update_hud()
				assert(scene.field.opal_riddle_texture(e) and scene.boss_charge_meter.visible and scene.boss_charge_meter.value>0)
				shown=true
		if b.sphinx_wards_raised>0:
			completed=true;break
		if b.phase!="wave":break
	assert(shown and completed)
	scene.show_menu();scene.start(30,true);await process_frame
	b=scene.battle
	assert(b.sell(Vector2i(2,6)) and b.sell(Vector2i(2,4)) and b.begin_wave())
	shown=false;completed=false
	for k in range(8000):
		b.step(0.05)
		for e in b.enemies:
			if e.type=="prismoracle" and e.oracle_charge>0.5:
				scene.update_hud()
				assert(scene.field.oracle_seal_texture(e) and scene.boss_charge_meter.value>0)
				shown=true
		if b.oracle_seals_released>0:
			completed=true;break
		if b.phase!="wave":break
	assert(shown and completed)
	print("NATIVE_BOSS_TELEGRAPH_BATTLE PASS genuine trial preparation, actual charges, HUD meters and missed wards without injected damage")
	quit()
