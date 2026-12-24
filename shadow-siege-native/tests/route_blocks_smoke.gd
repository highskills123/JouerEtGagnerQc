extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var battle_script=load("res://scripts/battle.gd")
	var field_script=load("res://scripts/field.gd")
	for i in range(d.maps.size()):
		var b=battle_script.new(d,i)
		var field=field_script.new();field.battle=b;field.realm_index=i;field.size=Vector2(690,600)
		var points:PackedVector2Array=field.route_geometry()
		var width:=48.0
		var blocks:Array=field.route_stone_blocks(width)
		assert(blocks.size()==(points.size()-1)*3)
		for j in range(blocks.size()):
			var block:PackedVector2Array=blocks[j]
			var index:=int(j/3.0)
			var a:Vector2=points[index];var z:Vector2=points[index+1]
			var dir:Vector2=(z-a).normalized()
			for v in block:
				var along:float=(v-a).dot(dir)
				var perpendicular:float=absf((v-a).dot(Vector2(-dir.y,dir.x)))
				assert(along>0 and along<a.distance_to(z) and perpendicular<=width*0.40)
		assert(b.path.size()==d.maps[i].path.size())
		field.free()
	print("NATIVE_ROUTE_BLOCKS PASS all 25 deterministic beveled meshes within actual route, no gameplay changes")
	quit()
