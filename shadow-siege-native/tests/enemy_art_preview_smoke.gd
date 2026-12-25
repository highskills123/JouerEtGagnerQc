extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.show_enemy_guide();await process_frame
	scene.enemy_search.text="rift";scene.enemy_search.text_changed.emit("rift");await process_frame
	assert(scene.enemy_guide_cards.riftduelist.panel.visible)
	scene.enemy_guide_cards.riftduelist.inspect.pressed.emit();await process_frame;await process_frame
	assert(scene.enemy_preview_dialog.visible and scene.enemy_preview_art.texture==scene.FIELD.RIFT_DUELIST_IDLE)
	assert(scene.enemy_preview_art.size.y>=350 and "two damaging guardians" in scene.enemy_preview_tip.text)
	assert("HP" in scene.enemy_preview_stats.text and scene.enemy_search.text=="rift")
	scene.enemy_preview_dialog.confirmed.emit();await process_frame
	assert(not is_instance_valid(scene.enemy_preview_dialog) and scene.enemy_search.text=="rift")
	scene.enemy_search.text="";scene.enemy_search.text_changed.emit("");scene.enemy_filter_buttons.boss.pressed.emit();await process_frame
	scene.enemy_guide_cards.sphinx.inspect.pressed.emit();await process_frame
	assert(scene.enemy_preview_art.texture==scene.FIELD.PAINTED_SPHINX and scene.enemy_filter=="boss")
	assert(scene.enemy_preview_dialog.title==str(scene.catalog.enemies.sphinx.name))
	scene.enemy_preview_dialog.canceled.emit();await process_frame
	assert(not is_instance_valid(scene.enemy_preview_dialog) and scene.enemy_filter=="boss")
	assert(scene.campaign.export_backup()==stable and scene.battle==null)
	print("NATIVE_ENEMY_ART_PREVIEW PASS actual large original Rift and Sphinx portraits, genuine stats/counters, preserved Codex queries and filters")
	quit()
