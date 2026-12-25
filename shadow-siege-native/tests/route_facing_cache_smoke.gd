extends SceneTree
func _initialize()->void:call_deferred("run")
func original(route:Array[Vector2],idx:int)->float:
	for i in range(idx,-1,-1):
		var dx:float=route[i+1].x-route[i].x
		if not is_zero_approx(dx):return signf(dx)
	for i in range(idx+1,route.size()-1):
		var dx:float=route[i+1].x-route[i].x
		if not is_zero_approx(dx):return signf(dx)
	return 1.0
func run()->void:
	var f=load("res://scripts/field.gd").new()
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var B=load("res://scripts/battle.gd")
	var samples:int=0
	for realm in range(25):
		for difficulty in ["normal","siege"]:
			f.battle=B.new(d,realm,difficulty,"akira")
			f.ensure_facing_cache()
			var builds:int=f.facing_cache_builds
			for lane in range(2 if not f.battle.alternate_path.is_empty() else 1):
				var route:Array[Vector2]=f.battle.enemy_route({"lane":lane})
				for i in range(route.size()-1):
					assert(f.enemy_walk_facing({"lane":lane,"progress":float(i)+0.25})==original(route,i))
					samples+=1
			assert(f.facing_cache_builds==builds)
	var vertical:Array[Vector2]=[Vector2(1,0),Vector2(1,1),Vector2(1,2),Vector2(0,2)]
	assert(f.route_facing_table(vertical)==PackedFloat32Array([-1,-1,-1]))
	f.free()
	print("NATIVE_ROUTE_FACING_CACHE PASS exact original facing across all 25 maps and Siege paths, ",samples," segments, one lookup build per battle")
	quit()
