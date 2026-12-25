extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var art:Texture2D=scene.guardian_portrait("blade")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==768 and art.get_height()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
	assert(scene.guardian_portrait("nova") is AtlasTexture)
	scene.show_guardian_guide();await process_frame
	var row:HBoxContainer=scene.guardian_guide_cards.blade.get_child(0)
	assert(row.get_child(0)==scene.guardian_inspect_buttons.blade and row.get_child(0).get_child(0).texture==art)
	scene.skin_slot="guardian";scene.show_collection();await process_frame
	assert(scene.collection_previews.default.texture==art and scene.collection_ornaments.size()==6)
	scene.show_menu();await process_frame
	scene.start(0);await process_frame
	assert(scene.roster_buttons.blade.icon==art and scene.field.guardian_texture("blade")==art)
	scene._tile(Vector2i(1,1))
	var t:Dictionary=scene.battle.tower_at(Vector2i(1,1))
	var actual:Vector2i=t.cell
	scene.battle.add_fx(Vector2(actual),Vector2(actual)+Vector2(1,0),Color.WHITE,"shot",0.24)
	scene.battle.attack_fx[-1].time=0.12
	assert(scene.field.guardian_visual_offset(t).x>3 and t.cell==actual)
	print("NATIVE_PAINTED_BLADE PASS native guide, collection, tray and field use same original detailed transparent guardian, motion is visual only")
	quit()
