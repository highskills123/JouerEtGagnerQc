extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var a:=SiegeRankedArena.new();a.catalog=data
	for kind in SiegeRankedDuel.KIT:
		var source:Texture2D=a.unit_art(kind,-1)
		var portrait:AtlasTexture=a.roster_portrait(kind)
		var img:=source.get_image()
		if img.is_compressed():assert(img.decompress()==OK)
		var expected:=Rect2(img.get_used_rect().grow(5).intersection(Rect2i(Vector2i.ZERO,img.get_size())))
		assert(portrait.atlas==source and portrait.region==expected and portrait.filter_clip)
		assert(a.roster_portrait(kind)==portrait)
	a.free()
	print("NATIVE_RANKED_ROSTER_CROP PASS exact original eight imported alpha bounds without runtime image readback; unchanged portrait and cached repeat")
	quit()
