extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame
	scene.home_training_hall.pressed.emit();await process_frame
	scene.training_hall_buttons[28].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.crossroads_trial and b.alternate_path.size()==11 and b.max_lives==10 and b.map.waves==3)
	var g:int=b.gold
	assert(not b.place(Vector2i(1,1),"blade") and not b.place(Vector2i(3,0),"blade") and b.gold==g)
	assert(b.move_hero(Vector2i(4,0)))
	scene.field.interaction_mode="move";b.hero_cd=0
	assert(Vector2i(4,0) in scene.field.highlighted_cells() and Vector2i(3,4) in scene.field.highlighted_cells())
	assert(b.begin_wave());b.queue.clear();b.hero_attack_cd=100
	b.spawn("scout");b.spawn("swift")
	var a:Dictionary=b.enemies[0];var c:Dictionary=b.enemies[1]
	assert(a.lane==0 and c.lane==1 and b.point(a)==Vector2(0,2) and b.point(c)==Vector2(0,0))
	a.progress=3.0;c.progress=1.0
	assert(b.threat_progress(c)>b.threat_progress(a))
	c.progress=float(b.alternate_path.size()-1)-0.01
	var prior:int=b.lives
	b.step(0.05)
	assert(b.lives==prior-1 and b.enemies.size()==1)
	assert(scene.campaign.export_backup()==stable)
	# Real three-wave trial: overcommitting to the lower road loses.
	scene.start(28,true);await process_frame;b=scene.battle
	for pair in [[Vector2i(2,3),"spirit"],[Vector2i(3,6),"frost"],[Vector2i(4,6),"flame"],[Vector2i(5,6),"spirit"],[Vector2i(7,5),"blade"]]:
		assert(b.place(pair[0],pair[1]))
	for w in range(3):
		assert(b.begin_wave())
		for i in range(10000):
			b.step(0.05)
			if b.phase!="wave":break
		if b.phase!="build":break
	assert(b.phase=="lost" and scene.crossroads_journal.clears==0)
	# A deliberate two-lane formation and reinforcements wins perfectly.
	scene.start(28,true);await process_frame;b=scene.battle
	for pair in [[Vector2i(4,2),"spirit"],[Vector2i(5,2),"frost"],[Vector2i(7,2),"tide"],[Vector2i(7,0),"prism"],[Vector2i(2,3),"blade"],[Vector2i(4,3),"spirit"]]:
		assert(b.place(pair[0],pair[1]))
	for w in range(3):
		assert(b.begin_wave())
		for i in range(10000):
			b.step(0.05)
			if b.phase!="wave":break
		if b.phase!="build":break
		if w==0:
			assert(b.place(Vector2i(5,3),"flame"))
			assert(b.place(Vector2i(8,0),"spirit") or b.gold<125)
		elif w==1:
			assert(b.place(Vector2i(8,2),"glacier"))
			b.upgrade(Vector2i(7,0))
	assert(b.phase=="won" and b.lives==10 and scene.crossroads_journal.perfect==1)
	assert(scene.campaign.export_backup()==stable)
	print("NATIVE_CROSSROADS_DUAL_LANE PASS real two lanes, blocked terrain, lower-only defeat and deliberate two-lane 10/10 victory, separate record")
	quit()
