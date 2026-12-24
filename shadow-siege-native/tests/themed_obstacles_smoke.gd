extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(5):assert(scene.campaign.record_win(i,15,15))
	scene.chosen_difficulty="siege"
	var expected=["rock","rock","rock","ice","stump","obelisk"]
	for realm in range(6):
		scene.start(realm);await process_frame
		var b=scene.battle
		var art:Texture2D=scene.field.blocked_texture()
		assert(art.resource_path.ends_with("obstacle-"+expected[realm]+".webp"))
		var img:Image=art.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and art.get_width()==256)
		var gold:int=b.gold
		for cell in b.blocked_cells:assert(not b.place(cell,"blade"))
		assert(b.gold==gold)
	print("NATIVE_THEMED_OBSTACLES PASS painted rock, ice, roots, obelisk and actual unbuildable tiles on six realms")
	quit()
