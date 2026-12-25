extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_realms();await process_frame
	assert(scene.realm_buttons.size()==25 and scene.FIELD.PAINTED_REALMS.size()==25)
	var names:Dictionary={}
	for i in range(25):
		var path:String=scene.FIELD.PAINTED_REALMS[i]
		var hd:Texture2D=load(path)
		var icon:Texture2D=scene.realm_buttons[i].icon
		assert(hd.get_width()==1920 and hd.get_height()==1536)
		assert(icon.get_width()==480 and icon.get_height()==384 and icon.resource_path.begins_with("res://assets/realm-thumbnails/"))
		assert(icon.resource_path.get_file()==path.get_file() and not names.has(path))
		names[path]=true
	assert(names.size()==25)
	print("NATIVE_ALL_HD_REALMS PASS 25 distinct 1920x1536 battle maps, 25 actual 480x384 gallery thumbnails, 16x fewer thumbnail pixels")
	quit()
