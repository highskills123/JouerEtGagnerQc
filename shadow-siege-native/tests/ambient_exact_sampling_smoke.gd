extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var field=load("res://scripts/field.gd").new()
	field.size=Vector2(692,599)
	field.ensure_ambient_params()
	assert(field.ambient_phase_params.size()==12 and field.ambient_angle_params.size()==12)
	for realm in range(25):
		field.realm_index=realm
		for t in [0.0,0.033333333333,1.0,78.55,1234.25]:
			for i in range(12):
				var old:Dictionary=field.ambient_mote(i,t)
				var new:Vector4=field.ambient_components(i,t,old.kind in ["ember","bubble"])
				assert(Vector2(new.x,new.y)*field.size==old.position)
				assert(is_equal_approx(new.z,float(old.angle)) and is_equal_approx(new.w,float(old.color.a)))
				assert(is_equal_approx(field.ambient_angle_params[i][1],float(old.scale)))
	field.free()
	print("NATIVE_AMBIENT_EXACT PASS all 25 themes, 12 seeds and five elapsed times; original position, spin, alpha and scale retained")
	quit()
