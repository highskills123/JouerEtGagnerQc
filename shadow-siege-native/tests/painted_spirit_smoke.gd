extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var art:Texture2D=scene.guardian_portrait("spirit")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==768 and art.get_height()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
	scene.show_guardian_guide();await process_frame
	var row:HBoxContainer=scene.guardian_guide_cards.spirit.get_child(0)
	assert(row.get_child(0)==scene.guardian_inspect_buttons.spirit and row.get_child(0).get_child(0).texture==art)
	scene.skin_slot="guardian";scene.preview_guardian="spirit";scene.show_collection();await process_frame
	assert(scene.collection_previews.ember.texture==art and scene.collection_ornaments.size()==6)
	scene.show_menu();scene.start(0);await process_frame
	assert(scene.roster_buttons.spirit.icon==art and scene.field.guardian_texture("spirit")==art)
	assert(scene.battle.place(Vector2i(1,1),"spirit"))
	scene.battle.spawn("armor")
	var e:Dictionary=scene.battle.enemies[0];var t:Dictionary=scene.battle.tower_at(Vector2i(1,1));var before:float=e.hp
	scene.battle.tower_hit(t,e,10.0)
	assert(is_equal_approx(before-e.hp,10.0*(1.0-float(scene.catalog.enemies.armor.armor)*0.35)))
	print("NATIVE_PAINTED_SPIRIT PASS original alpha guide, field/tray/skins and actual armor pierce unchanged")
	quit()
