extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	preload("res://tests/map_compression_probe.gd").check_group({"lunarglass-observatory":2984470,"briar-crown-garden":2947032,"jade-labyrinth":2902054,"frozen-peaks":2877614,"ashen-temple":2786978})
	print("NATIVE_PAINTED_MAP_COMPRESSION_GARDENS PASS five additional original realms")
	quit()
