extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var found:=find_button(child,caption)
		if found!=null:return found
	return null
func enter(l:SiegeRuneDraftLobby,value:String)->void:
	l.seed_entry.text=value;l.seed_entry.text_changed.emit(value)
func run()->void:
	for mode in ["draft","fusion","spire"]:
		for hard in [false,true]:
			for seed in [1,738,2147483646]:
				var code:=SiegeRuneChallengeCode.encode(mode,hard,seed)
				var decoded:=SiegeRuneChallengeCode.decode(" "+code.to_lower()+" ")
				assert(decoded=={"mode":mode,"heroic":hard,"seed":seed} and code.length()<=24)
	for invalid in ["SS2-D-H-738","SS1-X-S-738","SS1-A-X-738","SS1-D-S--1","SS1-D-S-0","SS1-F-H-2147483647","SS1-A-H-0001","SS1-D-S-738-extra","SS1-F-S-+738","738"]:
		assert(SiegeRuneChallengeCode.decode(invalid).is_empty())
	assert(SiegeRuneChallengeCode.encode("other",false,738)=="" and SiegeRuneChallengeCode.encode("draft",true,0)=="")
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var backup:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	find_button(scene,"RUNE DRAFT").pressed.emit();await process_frame;await process_frame
	var l:SiegeRuneDraftLobby=scene.rune_draft_lobby
	assert(l.seed_entry.max_length>=SiegeRuneChallengeCode.encode("spire",true,2147483646).length())
	for mode in ["draft","fusion","spire"]:
		for hard in [false,true]:
			var code:=SiegeRuneChallengeCode.encode(mode,hard,738)
			enter(l,code);await process_frame;await process_frame
			assert(l.battle==null and l.seed_entry.text==code and l.challenge_code()==code and l.selected_challenge_mode()==mode and l.heroic==hard and l.challenge_loaded and l.daily_status.text.contains("CODE READY"))
			assert(l.private_button.visible==(mode=="draft") and l.seed_value==738)
			assert(l.get_viewport_rect().encloses(l.play_button.get_global_rect()))
	# Manual selection clears the loaded indicator and invalid seed cannot
	# silently start another map or request a room with an unrelated seed.
	l.classic_button.pressed.emit();assert(not l.challenge_loaded and l.seed_entry.text=="738")
	enter(l,"SS1-A-H-2147483647");l.play_button.pressed.emit()
	assert(l.battle==null and l.daily_status.text.contains("Invalid seed or challenge code"))
	l.private_button.pressed.emit();assert(scene.rune_draft_lobby==l and l.battle==null)
	enter(l,"99999999999999999999");l.play_button.pressed.emit();assert(l.battle==null)
	# Manual typing can reach a valid shorter seed before the final digits;
	# retain the complete editable code until Play explicitly normalizes it.
	var full:="SS1-A-H-738"
	for i in range(1,full.length()+1):enter(l,full.left(i))
	assert(l.seed_entry.text==full and l.seed_value==738 and l.challenge_loaded)
	await process_frame;await process_frame
	var target:=l.selection_play_target()
	assert(target.mode=="spire" and target.difficulty=="heroic" and target.cells==41)
	var e:=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.global_position=target.center;e.position=target.center;e.pressed=true
	root.push_input(e,true);e.pressed=false;root.push_input(e,true);await process_frame;await process_frame
	var b:=l.battle as SiegeRuneFusionBattle
	var reference:=SiegeRuneFusionBattle.new(l.catalog,738,true,true)
	assert(b!=null and b.astral_spire and b.heroic and b.seed_value==738 and b.offers==reference.offers and b.path==reference.path and l.challenge_code()=="SS1-A-H-738" and scene.campaign.export_backup()==backup)
	print("NATIVE_RUNE_CHALLENGE_CODE PASS strict six variants and seed boundaries, real menu code import and invalid rejection, deterministic Heroic Spire launch, campaign unchanged")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;quit()
