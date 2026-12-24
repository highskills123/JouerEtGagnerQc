extends SceneTree
func _initialize()->void:
	var expected:Dictionary={"hero":Vector2i(4,7),"guardian":Vector2i(3,33),"enemy":Vector2i(6,75)}
	var count:=0
	for name in expected:
		var texture:Texture2D=load("res://assets/td-"+name+"-atlas.svg")
		var img:=texture.get_image()
		var hashes:Dictionary={}
		var grid:Vector2i=expected[name]
		assert(img.get_size()==grid*64)
		for y in range(grid.y):
			for x in range(grid.x):
				var cell:=img.get_region(Rect2i(x*64,y*64,64,64))
				assert(cell.get_used_rect().has_area(),"%s empty frame %d,%d" % [name,x,y])
				count+=1
				if x==0:
					var key:int=hash(cell.get_data())
					assert(not hashes.has(key),"Duplicate row portrait "+name)
					hashes[key]=true
	assert(count==577)
	print("NATIVE_ATLAS_PIXELS PASS 577 nonempty frames, 115 distinct row portraits")
	quit()
