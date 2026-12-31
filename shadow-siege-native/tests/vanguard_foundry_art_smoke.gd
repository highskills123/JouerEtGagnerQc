extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var p:="res://art_masters/vanguard-obsidian-foundry-"
	var meta:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(p+"source.json"))
	var runtime:=SiegeVanguardTerrain.FOUNDRY_DUEL_ART
	for row in [[p+"source.png",1114,1411,"source_sha256"],[runtime,1215,1539,"runtime_sha256"],[p+"master-4k.webp",3240,4104,"master_sha256"]]:
		var im:Image=(load(row[0]) as Texture2D).get_image() if row[0]==runtime else Image.load_from_file(row[0]);assert(im!=null and im.get_width()==row[1] and im.get_height()==row[2])
		assert(FileAccess.get_sha256(row[0])==meta[row[3]])
	assert(meta.master_is_upscaled and meta.master_note.contains("not native 4K"))
	print("NATIVE_FOUNDRY_ART PASS generated original 1114x1411, exact 1215x1539 runtime, archival enlarged 3240x4104; hashes verified")
	quit()
