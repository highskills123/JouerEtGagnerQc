extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;await process_frame
	var b=scene.battle;var f=scene.field;f.set_process(false)
	assert(not scene.focus_living_boss() and f.camera_zoom==1.0)
	assert(b.begin_wave());b.spawn("boss");b.enemies[-1].progress=7.2
	b.spawn("sphinx");b.enemies[-1].progress=1.1
	scene.update_hud();await process_frame
	var snapshot:Array=[b.gold,b.lives,b.wave,b.elapsed,b.hero_cell,b.towers.size(),b.enemies[0].hp,b.enemies[0].progress]
	var click:=InputEventScreenTouch.new();click.pressed=false;scene.boss_portrait.gui_input.emit(click)
	await process_frame;await process_frame;await process_frame
	assert(f.camera_zoom==1.35 and scene.battle_overview.visible and scene.zoom_button.text=="ZOOM −")
	var boss_screen:Vector2=f.position+f.center(b.point(b.enemies[0]))
	assert(Rect2(Vector2.ZERO,f.camera_bounds()).has_point(boss_screen))
	assert(snapshot==[b.gold,b.lives,b.wave,b.elapsed,b.hero_cell,b.towers.size(),b.enemies[0].hp,b.enemies[0].progress])
	f.camera_pan(Vector2(10000,10000));assert(f.position==Vector2.ZERO)
	assert(scene.focus_living_boss());await process_frame
	assert(Rect2(Vector2.ZERO,f.camera_bounds()).has_point(f.position+f.center(b.point(b.enemies[0]))))
	b.hit(b.enemies[0],100000,1.0,true);scene.update_hud()
	assert(scene.focus_living_boss());await process_frame
	assert(Rect2(Vector2.ZERO,f.camera_bounds()).has_point(f.position+f.center(b.point(b.enemies[1]))))
	b.hit(b.enemies[1],100000,1.0,true);scene.update_hud()
	assert(not scene.focus_living_boss())
	scene.zoom_button.pressed.emit();await process_frame;await process_frame
	assert(f.camera_zoom==1.0 and f.position==Vector2.ZERO)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_BOSS_CAMERA_FOCUS PASS real portrait touch centers current living boss, keeps true 35 percent zoom and pan, switches after defeat, no combat state mutation")
	quit()
