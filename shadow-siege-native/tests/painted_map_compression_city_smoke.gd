extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	preload("res://tests/map_compression_probe.gd").check_group({"opal-cathedral":2750622,"celestial-archive":2621846,"aurora-observatory":2597654,"crimson-shrine":2591438,"scarlet-skyline":2555768})
	print("NATIVE_PAINTED_MAP_COMPRESSION_CITY PASS five additional original realms")
	quit()
