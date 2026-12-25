extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var before=scene.campaign.records.duplicate(true)
	scene.home_armory.pressed.emit();await process_frame;scene.home_guardians.pressed.emit();await process_frame
	scene.enemy_guide_button.pressed.emit();await process_frame
	assert(scene.enemy_guide_cards.size()==scene.catalog.enemies.size())
	assert(scene.enemy_guide_cards.size()==55)
	assert(scene.enemy_guide_cards.riftduelist.portrait.texture==scene.FIELD.RIFT_DUELIST_IDLE)
	assert(scene.enemy_guide_cards.monarch.portrait.texture==scene.PAINTED_MONARCH)
	assert(not scene.enemy_guide_cards.has("monarch-ward"))
	scene.enemy_filter_buttons.boss.pressed.emit();await process_frame
	assert(scene.enemy_count.text.begins_with("18 /"))
	scene.enemy_search.text="lattice"
	scene.enemy_search.text_changed.emit("lattice");await process_frame
	assert(scene.enemy_count.text.begins_with("1 /") and scene.enemy_guide_cards.monarch.panel.visible)
	scene.enemy_filter_buttons.all.pressed.emit();await process_frame
	assert(scene.enemy_count.text.begins_with("2 /"))
	scene.enemy_search.text=""
	scene.enemy_search.text_changed.emit("");scene.enemy_filter_buttons.support.pressed.emit();await process_frame
	assert(scene.enemy_count.text.begins_with("12 /"))
	assert(scene.campaign.records==before and scene.battle==null)
	print("NATIVE_ENEMY_CODEX PASS shared tactical counter, actual portraits, 55 unique enemies, compound filters and no campaign mutation")
	quit()
