extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://blade-ember-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	scene.campaign=campaign_script.new(25,path)
	scene.skin_slot="guardian";scene.show_collection();await process_frame
	var original:Texture2D=scene.guardian_portrait("blade")
	var ember:Texture2D=scene.guardian_portrait("blade","ember")
	assert(ember!=original and ember.get_width()==384 and ember.get_height()==384)
	var img:Image=ember.get_image()
	if img.is_compressed():img.decompress()
	assert(img.detect_alpha()!=Image.ALPHA_NONE and scene.collection_previews.ember.texture==ember and scene.collection_previews.ember.self_modulate==Color.WHITE)
	assert(scene.collection_buttons.ember.disabled and not scene.campaign.equip_skin("guardian","ember"))
	assert(scene.campaign.record_win(0,15,15))
	scene.show_collection();await process_frame
	assert(not scene.collection_buttons.ember.disabled)
	scene.collection_buttons.ember.pressed.emit();await process_frame
	assert(scene.campaign.guardian_skin=="ember" and campaign_script.new(25,path).guardian_skin=="ember")
	var stats:Dictionary=scene.catalog.towers.blade.duplicate(true)
	scene.show_menu();scene.start(0);await process_frame
	assert(scene.field.guardian_texture("blade")==ember and scene.roster_buttons.blade.icon==ember)
	assert(scene.battle.place(Vector2i(1,1),"blade") and scene.battle.gold==int(scene.battle.map.gold)-int(stats.cost))
	assert(scene.catalog.towers.blade==stats)
	assert(scene.field.guardian_texture("frost")==scene.guardian_portrait("frost"))
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_BLADE_EMBER PASS distinct armor preview, three-star unlock, persistent real field/roster, unchanged stats")
	quit()
