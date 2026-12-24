extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://guardian-unlock-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	scene.campaign=campaign_script.new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-checkpoint")
	assert(scene.campaign.available_guardians(scene.catalog).size()==13)
	scene.start(0);await process_frame
	assert(scene.roster_buttons.etcher.disabled and "9 ★" in scene.roster_buttons.etcher.text)
	var gold:int=scene.battle.gold
	assert(not scene.battle.place(Vector2i(1,1),"etcher") and scene.battle.gold==gold)
	assert(scene.battle.place(Vector2i(1,1),"blade"))
	for i in range(4):
		assert(scene.campaign.record_win(i,15,15))
		assert(scene.campaign.available_guardians(scene.catalog).size()==[19,24,29,33][i])
	scene.start(0);await process_frame
	assert(not scene.roster_buttons.etcher.disabled and scene.battle.place(Vector2i(1,1),"etcher"))
	# Existing checkpoint from all-guardians legacy is never stripped.
	scene.campaign=campaign_script.new(25,path+"-fresh")
	scene.show_menu();scene.resume_checkpoint();await process_frame
	assert(scene.battle.tower_at(Vector2i(1,1)).type=="etcher" and scene.battle.guardian_available("etcher"))
	scene.start(23,true);await process_frame
	assert(scene.battle.guardian_available("weaver") and not scene.roster_buttons.weaver.disabled)
	scene.start(0,false,true);await process_frame
	assert(scene.battle.guardian_available("weaver"))
	assert(scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_GUARDIAN_UNLOCK PASS 13/19/24/29/33 earnable, real placement guard, legacy formation/training remain accessible")
	quit()
