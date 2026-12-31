extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	for item in [["vanguard-duel",1754,896,1512,936,4095,2535],["vanguard-grand",1254,1254,1536,1536,4096,4096],["vanguard-emerald-stair",1086,1448,1170,1530,3120,4080]]:
		var name:String=item[0];var art:Texture2D=load("res://assets/"+name+"-painted.webp")
		assert(art.get_width()==item[3] and art.get_height()==item[4])
		var notes:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art_masters/"+name+"-source.json"))
		assert(notes.original_dimensions.map(func(n):return int(n))==[item[1],item[2]] and notes.master_dimensions.map(func(n):return int(n))==[item[5],item[6]] and notes.master_is_upscaled)
		assert(FileAccess.get_sha256("res://art_masters/"+name+"-source.png")==notes.source_sha256 and FileAccess.file_exists("res://art_masters/"+name+"-master-4k.webp"))
	print("NATIVE_VANGUARD_ART PASS original grand, classic duel and portrait Emerald Stair floor textures, exact runtime ratio and independent enlarged archival masters")
	quit()
