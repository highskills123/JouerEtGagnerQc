extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://detail-skin-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,path)
	var before:String=scene.campaign.export_backup()
	scene.show_collection();await process_frame
	var event:=InputEventScreenTouch.new();event.pressed=true
	scene.collection_previews.solar.gui_input.emit(event);await process_frame
	assert(scene.skin_detail_art.texture==scene.hero_portrait("akira","solar") and scene.skin_detail_art.size.y>=380)
	assert(scene.skin_detail_equip.disabled and "36 more stars" in scene.skin_detail_status.text and scene.campaign.export_backup()==before)
	scene.skin_detail_equip.pressed.emit();assert(scene.campaign.export_backup()==before)
	scene.skin_detail_back.pressed.emit();await process_frame
	for i in range(12):assert(scene.campaign.record_win(i,15,15))
	scene.show_collection();await process_frame
	var mouse:=InputEventMouseButton.new();mouse.button_index=MOUSE_BUTTON_LEFT;mouse.pressed=true
	scene.collection_previews.solar.gui_input.emit(mouse);await process_frame
	assert(not scene.skin_detail_equip.disabled and "OWNED" in scene.skin_detail_status.text)
	scene.skin_detail_equip.pressed.emit();await process_frame
	assert(scene.campaign.hero_skin=="solar" and "EQUIPPED" in scene.skin_detail_status.text)
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_SKIN_DETAIL PASS full locked preview, no mutation, earned equip and return")
	quit()
