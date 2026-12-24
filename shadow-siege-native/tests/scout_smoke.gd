extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.start(0)
	await process_frame
	var b=scene.battle
	var intel:Array=b.next_wave_intel()
	assert(intel.size()==1 and intel[0].count==7 and intel[0].type=="scout")
	scene.scout_button.pressed.emit()
	await process_frame
	assert(scene.scout_dialog.visible)
	assert(b.wave==0 and b.gold==scene.catalog.maps[0].gold and b.phase=="build")
	scene.scout_dialog.confirmed.emit()
	await process_frame
	b.begin_wave()
	assert(b.next_wave_intel().is_empty() and scene.scout_button.disabled)
	scene.show_menu();scene.start(5,true)
	intel=scene.battle.next_wave_intel()
	var count:int=0
	var has_boss:=false
	for row in intel:
		count+=int(row.count)
		if row.type=="boss":has_boss="reserve" in row.tip
	assert(count==6 and has_boss)
	print("NATIVE_SCOUT PASS real queue counts, boss counter tip and non-spending native dialog")
	quit()
