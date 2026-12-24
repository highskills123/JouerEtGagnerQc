extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	assert(scene.portrait_art.texture!=null)
	assert(scene.portrait_art.texture is AtlasTexture and scene.portrait_art.texture.atlas.get_width()==1440 and scene.portrait_art.texture.get_width()==860)
	var data:Dictionary=scene.catalog
	var paths:Dictionary={}
	var field_script=load("res://scripts/field.gd")
	var battle_script=load("res://scripts/battle.gd")
	for i in range(data.maps.size()):
		var field=field_script.new()
		field.battle=battle_script.new(data,i)
		field.realm_index=i
		root.add_child(field)
		await process_frame
		assert(field.backdrop!=null and field.backdrop.get_width()>0)
		assert(not paths.has(field.backdrop_path))
		field.size=Vector2(690,610)
		var route:PackedVector2Array=field.route_geometry()
		assert(route.size()==field.battle.path.size())
		for j in range(route.size()):
			assert(route[j]==field.center(field.battle.path[j]))
			assert(Rect2(Vector2.ZERO,field.size).has_point(route[j]))
		paths[field.backdrop_path]=true
		field.queue_free()
	scene.start(0)
	await process_frame
	assert(scene.roster.get_child_count()==data.towers.size())
	for b in scene.roster.get_children():
		assert(b.icon!=null)
	assert(scene.field.size.x>0 and scene.field.size.y>=500)
	print("NATIVE_ART PASS ",paths.size()," realm textures, menu illustration and ",scene.roster.get_child_count()," guardian portraits")
	quit()
