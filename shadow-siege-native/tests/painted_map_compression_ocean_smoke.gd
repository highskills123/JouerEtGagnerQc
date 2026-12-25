extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	preload("res://tests/map_compression_probe.gd").check_group({"abyssal-harbor":3297096,"coral-sanctum":3233144,"prismforge-bastion":3177142,"frostspire-citadel":3143540,"neon-harbor":2989396})
	print("NATIVE_PAINTED_MAP_COMPRESSION_OCEAN PASS five more original realms")
	quit()
