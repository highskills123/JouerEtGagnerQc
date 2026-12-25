extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	# This source-only check compares Godot's actual imported image to
	# the original decoded WebP at the full native dimensions.
	var baseline={"dawnwatch-keep":3610668,"spirit-forest":3512338,"threefold-citadel":3412756,"sakura-gate":3373924,"emberglass-palace":3332828}
	preload("res://tests/map_compression_probe.gd").check_group(baseline)
	print("NATIVE_PAINTED_MAP_COMPRESSION PASS first five original realms")
	quit()
