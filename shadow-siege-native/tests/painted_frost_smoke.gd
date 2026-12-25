extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var art:Texture2D=scene.guardian_portrait("frost")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==768 and art.get_height()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
	assert(scene.guardian_portrait("nova") is AtlasTexture)
	scene.show_guardian_guide();await process_frame
	var row:HBoxContainer=scene.guardian_guide_cards.frost.get_child(0)
	assert(row.get_child(0)==scene.guardian_inspect_buttons.frost and row.get_child(0).get_child(0).texture==art)
	scene.skin_slot="guardian";scene.preview_guardian="frost";scene.show_collection();await process_frame
	assert(scene.collection_previews.ember.texture==art and scene.collection_ornaments.size()==6)
	scene.show_menu();await process_frame
	scene.start(0);await process_frame
	assert(scene.roster_buttons.frost.icon==art and scene.field.guardian_texture("frost")==art)
	assert(scene.battle.place(Vector2i(1,1),"frost"))
	scene.battle.spawn("scout");var e:Dictionary=scene.battle.enemies[0]
	var t:Dictionary=scene.battle.tower_at(Vector2i(1,1))
	scene.battle.tower_hit(t,e,1.0)
	assert(e.slow==2.0)
	scene.battle.add_fx(Vector2(t.cell),Vector2(t.cell)+Vector2(1,0),Color.WHITE,"shot",0.24)
	scene.battle.attack_fx[-1].time=0.12
	assert(scene.field.guardian_visual_offset(t).x>3 and t.cell==Vector2i(1,1))
	print("NATIVE_PAINTED_FROST PASS detailed alpha with unchanged freeze mechanics, native guide, field, tray and skin")
	quit()
