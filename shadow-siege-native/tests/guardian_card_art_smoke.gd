extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame;await process_frame
	assert(scene.roster_buttons.size()==33)
	var b:Button=scene.roster_buttons.blade
	var f:Button=scene.roster_buttons.frost
	var p:Button=scene.roster_buttons.prism
	assert(b.icon==scene.guardian_portrait("blade") and b.get_theme_constant("icon_max_width")>=80)
	assert("DAMAGE" in b.text and "70 G" in b.text and not "70.0" in b.text)
	assert("CONTROL" in f.text and "SUPPORT" in p.text)
	assert(b.get_theme_stylebox("normal").border_color!=f.get_theme_stylebox("normal").border_color)
	assert(b.get_theme_stylebox("pressed").border_color==Color("#ffe09a") and b.button_pressed)
	assert(scene.field.get_global_rect().size.y>=500)
	f.pressed.emit();scene._tile(Vector2i(1,1));await process_frame
	assert(scene.battle.tower_at(Vector2i(1,1)).type=="frost" and f.button_pressed)
	print("NATIVE_GUARDIAN_CARD_ART PASS large role portrait cards, selection, real placement and battlefield size")
	quit()
