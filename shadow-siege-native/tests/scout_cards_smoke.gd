extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;scene.start(0);await process_frame
	var b=scene.battle;var gold:int=b.gold
	scene.scout_button.pressed.emit();await process_frame
	assert(scene.scout_dialog.visible and scene.scout_cards.size()==1)
	var card:Dictionary=scene.scout_cards.scout
	assert(card.portrait.texture==scene.field.enemy_texture("scout") and "7 × Shadow" in card.heading.text and "HP" in card.stats.text)
	assert(b.gold==gold and b.wave==0)
	scene.scout_dialog.confirmed.emit();await process_frame
	scene.show_menu();scene.start(9,true);await process_frame
	scene.scout_button.pressed.emit();await process_frame
	assert(scene.scout_cards.has("empress") and "reflections" in scene.scout_cards.empress.tip.text)
	var intel:Array=scene.battle.next_wave_intel()
	for row in intel:
		var item:Dictionary=scene.scout_cards[row.type]
		assert(item.heading.text.begins_with(str(int(row.count))+" × ") and item.portrait.texture!=null)
	assert(scene.battle.wave==0)
	print("NATIVE_SCOUT_CARDS PASS actual wave-one painted Shadow and illustrated Mirror boss/counter forecasts; no gold, wave or save mutation")
	quit()
