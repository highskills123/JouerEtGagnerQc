extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var campaign:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	assert(scene.custom_mode_cards.size()==12 and scene.custom_filter_buttons.size()==4)
	assert(scene.custom_filter=="ALL" and scene.custom_filter_buttons.ALL.button_pressed and not scene.custom_feature.visible)
	var expected={"ALL":12,"SOLO":8,"TEAM":5,"PRIVATE":5}
	for group in ["SOLO","TEAM","PRIVATE","ALL"]:
		var b:Button=scene.custom_filter_buttons[group]
		assert(scene.get_viewport_rect().encloses(b.get_global_rect()))
		b.pressed.emit();await process_frame;await process_frame
		assert(scene.custom_filter==group and scene.custom_filter_buttons[group].button_pressed)
		assert(scene.custom_filter_buttons.values().filter(func(x):return x.button_pressed).size()==1)
		var cards:Array=scene.custom_mode_cards.filter(func(c):return c.visible)
		assert(cards.size()==expected[group])
		assert(scene.custom_feature.visible==(group!="ALL"))
		if group!="ALL":
			assert(scene.custom_feature_art.texture!=null and scene.custom_feature_art.size.y>60 and scene.get_viewport_rect().encloses(scene.custom_feature.get_global_rect()))
			assert(not scene.custom_feature_detail.text.is_empty())
		for card in cards:assert(scene.get_viewport_rect().encloses(card.get_global_rect()))
		if group=="PRIVATE":
			assert(find_button(scene,"SHARED SIEGE • PRIVATE").visible and not find_button(scene,"MAZE TD").visible and not find_button(scene,"SWITCHBACK SIEGE").visible)
	# Filtered entry is an actual mode, never a preview-only card.
	scene.custom_filter_buttons.SOLO.pressed.emit();await process_frame;find_button(scene,"MAZE TD").pressed.emit();await process_frame
	assert(scene.maze_lobby!=null and not scene.custom_games_open)
	scene.handle_native_back();await process_frame;assert(scene.custom_games_open and scene.custom_filter=="ALL")
	scene.custom_filter_buttons.SOLO.pressed.emit();await process_frame
	var switchback:=find_button(scene,"SWITCHBACK SIEGE")
	assert(switchback.visible and switchback.icon.resource_path==SiegeCrossroadsTerrain.CROSSROADS_ART)
	switchback.pressed.emit();await process_frame;await process_frame
	assert(is_instance_valid(scene.crossroads_lobby) and not scene.custom_games_open and scene.crossroads_lobby.battle.wave==0)
	scene.handle_native_back();await process_frame;assert(scene.custom_games_open and scene.custom_filter=="ALL")
	scene.custom_filter_buttons.TEAM.pressed.emit();await process_frame
	find_button(scene,"VANGUARD CLASH").pressed.emit();await process_frame;await process_frame
	assert(scene.vanguard_lobby!=null and scene.vanguard_lobby.party_size==1 and not scene.custom_games_open)
	scene.handle_native_back();await process_frame;assert(scene.custom_games_open)
	assert(scene.campaign.export_backup()==campaign)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_CUSTOM_FILTERS PASS four actual categories, all controls fit, real filtered Maze entry, back and unchanged campaign")
	quit()
