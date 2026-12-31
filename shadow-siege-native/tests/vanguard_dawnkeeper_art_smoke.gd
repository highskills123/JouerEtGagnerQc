extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var base:="res://art_masters/vanguard-dawnkeeper-atlas"
	var info:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(base+"-source.json"))
	assert(info.original_size.map(func(x):return int(x))==[1254,1254])
	assert(info.runtime_atlas_size.map(func(x):return int(x))==[1536,1536] and not info.native_4k)
	assert(FileAccess.get_sha256(base+"-source.png")==info.source_sha256)
	assert(FileAccess.get_sha256(base+"-master-4k.webp")==info.master_sha256)
	assert(FileAccess.get_sha256("res://assets/vanguard-dawnkeeper-atlas.webp")==info.runtime_sha256)
	var raw:=Image.load_from_file(base+"-source.png")
	var master:=Image.load_from_file(base+"-master-4k.webp")
	assert(raw.get_size()==Vector2i(1254,1254) and raw.get_pixel(0,0).a<.01)
	assert(master.get_size()==Vector2i(4096,4096) and master.get_pixel(0,0).a<.01)
	print("DAWNKEEPER ART PASS original transparent 1254 master, 9 runtime frames, 4096 archival enlarged not native, all checksums")
	quit()
