extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var art:Texture2D=load("res://assets/switchback-siege-painted.webp")
	assert(art!=null and art.get_width()==1360 and art.get_height()==1040 and is_equal_approx(float(art.get_width())/art.get_height(),17.0/13.0))
	var notes:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art_masters/switchback-siege-source.json"))
	assert(notes.original_dimensions.map(func(n):return int(n))==[1433,1098] and notes.runtime_dimensions.map(func(n):return int(n))==[1360,1040] and notes.master_dimensions.map(func(n):return int(n))==[4096,3132] and notes.master_is_upscaled)
	assert(FileAccess.get_sha256("res://art_masters/switchback-siege-source.png")==notes.source_sha256)
	assert(FileAccess.file_exists("res://art_masters/switchback-siege-master-4k.webp"))
	print("NATIVE_CROSSROADS_ART PASS original terrain, exact 17:13 optimized runtime, separate honest enlarged archive")
	quit()
