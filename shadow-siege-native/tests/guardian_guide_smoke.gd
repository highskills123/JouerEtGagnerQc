extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;await process_frame
	var before:String=scene.campaign.export_backup()
	scene.home_armory.pressed.emit();await process_frame
	assert(scene.home_guardians.size.x>=150 and scene.home_guardians.size.y>=72)
	scene.home_guardians.pressed.emit();await process_frame
	assert(scene.guardian_guide_cards.size()==33 and scene.guardian_count.text=="33 / 33 guardians")
	scene.guardian_search.text="Harmony";scene.guardian_search.text_changed.emit("Harmony")
	assert(scene.guardian_guide_cards.harp.visible and scene.guardian_count.text=="1 / 33 guardians")
	scene.guardian_search.text_changed.emit("Mirror Husk")
	assert(scene.guardian_guide_cards.flame.visible and scene.guardian_guide_cards.phoenix.visible and not scene.guardian_guide_cards.blade.visible)
	scene.guardian_search.text_changed.emit("NONEZZ");assert(scene.guardian_count.text=="0 / 33 guardians")
	scene.guardian_search.text_changed.emit("");assert(scene.guardian_count.text=="33 / 33 guardians")
	assert(scene.campaign.export_backup()==before and scene.battle==null)
	scene.show_menu();await process_frame
	assert(scene.home_armory.is_visible_in_tree())
	print("NATIVE_GUARDIAN_GUIDE PASS 33 live base-stat cards, portrait search and tactical query, campaign untouched")
	quit()
