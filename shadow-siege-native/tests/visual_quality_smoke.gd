extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	assert(scene.visual_quality=="cinematic")
	var campaign:String=scene.campaign.export_backup()
	scene.show_options_menu();await process_frame
	assert("CINEMATIC" in scene.effects_option.text)
	scene.effects_option.pressed.emit();assert(scene.visual_quality=="balanced" and "BALANCED" in scene.effects_option.text)
	assert(scene.campaign.export_backup()==campaign)
	scene.queue_free();await process_frame
	var second=load("res://main.tscn").instantiate();root.add_child(second);await process_frame
	assert(second.visual_quality=="balanced")
	second.start(0);await process_frame
	assert(second.field.effect_budget()==7 and second.field.backdrop.get_width()==1920 and second.field.hero_texture().get_width()==768)
	assert(second.battle.begin_wave());second.battle.queue.clear();second.battle.spawn("scout")
	var e:Dictionary=second.battle.enemies[0];e.hp=1000;e.max_hp=1000
	assert(second.battle.cast(Vector2i(second.battle.point(e).round())) and e.hp<1000 and second.battle.attack_fx[-1].hero_spell=="akira")
	print("NATIVE_VISUAL_QUALITY PASS persisted optional lightweight VFX, HD art and true skill unchanged")
	quit()
