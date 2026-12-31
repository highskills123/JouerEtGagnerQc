extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.home_modes.pressed.emit();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.home_crossroads.pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.crossroads_trial and b.place(Vector2i(6,0),"frost") and b.begin_wave())
	var frames:Dictionary={};var healed:=false
	for k in range(700):
		b.step(0.05)
		for e in b.enemies:
			if e.type=="healer":frames[scene.field.enemy_walk_frame(e)]=true
		if b.attack_fx.any(func(f):return f.kind=="heal"):
			healed=true
			var fx:Dictionary=b.attack_fx.filter(func(f):return f.kind=="heal")[0]
			assert(scene.field.heal_art_texture(fx)==scene.field.HEALING_SIGIL_ART)
		if healed and frames.size()==4:break
		if b.phase!="wave":break
	assert(healed and frames.size()==4)
	print("NATIVE_CROSSROADS_SHAMAN_VISUAL PASS actual trial, legal Frost pad, 4 real Shaman walking poses and genuine ally heal without forced spawn/damage")
	quit()
