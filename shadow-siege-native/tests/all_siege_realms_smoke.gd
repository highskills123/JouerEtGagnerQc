extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	for i in range(25):
		for mode in ["normal","hard","nightmare"]:
			var old=DATA.new(d,i,mode)
			assert(old.alternate_path.is_empty() and old.blocked_cells.is_empty())
		var b=DATA.new(d,i,"siege")
		assert(b.alternate_path.size()>5 and b.alternate_path[0]!=b.path[0] and b.alternate_path.back()==b.path.back())
		for j in range(b.alternate_path.size()-1):assert(b.alternate_path[j].distance_to(b.alternate_path[j+1])==1.0)
		var gold:int=b.gold
		for cell in b.blocked_cells:assert(not b.place(cell,"blade"))
		assert(b.gold==gold)
	scene.home_modes.pressed.emit();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.adventure_difficulty_buttons.siege.pressed.emit()
	assert("all 25 realms" in scene.adventure_difficulty_detail.text)
	print("NATIVE_ALL_SIEGE_REALMS PASS 25 distinct connected dual approaches, unchanged three legacy difficulties, blocked pads and native UI")
	quit()
