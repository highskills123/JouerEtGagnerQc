extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame;await process_frame
	assert(scene.ACTION_ART.size()==8)
	var hashes:Dictionary={}
	for key in scene.ACTION_ART:
		var img:Image=scene.ACTION_ART[key].get_image()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().has_area())
		hashes[hash(img.get_data())]=true
	assert(hashes.size()==8)
	assert(scene.launch.icon==scene.ACTION_ART.march and scene.pause_button.icon==scene.ACTION_ART.pause)
	assert(scene.speed_button.icon==scene.ACTION_ART.speed and scene.scout_button.icon==scene.ACTION_ART.scout)
	assert(scene.move_button.icon==scene.ACTION_ART.move and scene.upgrade_button.icon==null and not scene.upgrade_button.visible)
	assert(scene.sell_button.icon==scene.ACTION_ART.sell and scene.priority_button.icon==scene.ACTION_ART.target)
	scene.pause_button.pressed.emit();assert(scene.paused and scene.pause_button.icon==scene.ACTION_ART.march and scene.pause_button.text=="RESUME")
	scene.pause_button.pressed.emit();assert(not scene.paused and scene.pause_button.icon==scene.ACTION_ART.pause)
	scene.zoom_button.pressed.emit();await process_frame;await process_frame
	for c in [scene.launch,scene.pause_button,scene.speed_button,scene.scout_button,scene.move_button,scene.skill_button]:
		assert(c.size.y>=72 and c.get_global_rect().end.x<=scene.get_viewport_rect().end.x+1)
	assert(scene.battle.wave==0 and scene.battle.towers.is_empty())
	# Generic upgrade icon is deliberately replaced by the real next-tier
	# seal only when the actual selection exposes the upgrade action.
	scene._tile(Vector2i(1,1));await process_frame
	assert(scene.battle.towers.size()==1 and scene.battle.towers[0].level==1)
	assert(scene.upgrade_button.visible and scene.upgrade_button.icon==SiegeGuardianTierFX.badge_icon(2))
	print("NATIVE_BATTLE_ACTION_ART PASS eight distinct game action emblems, pause/resume state, visible touch targets, actual selected next-tier icon, no combat change")
	quit()
