extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for hero in ["akira","yuki","ren"]:
		scene.chosen_hero=hero;scene.start(0);await process_frame
		var b=scene.battle;assert(b.begin_wave());b.queue.clear()
		assert(not b.cast(Vector2i(0,0)) and b.attack_fx.is_empty())
		b.spawn("scout");var e:Dictionary=b.enemies[0];e.hp=1000;e.max_hp=1000
		var loc:=Vector2i(b.point(e).round())
		assert(b.cast(loc) and e.hp<1000)
		assert(b.attack_fx[-1].kind=="skill" and b.attack_fx[-1].hero_spell==hero)
		assert(b.attack_fx[-1].target==Vector2(loc))
		assert(scene.field.fx_particle_samples(10,7)==scene.field.fx_particle_samples(10,7))
		assert(scene.field.fx_particle_samples(100,7).size()==12 and scene.field.CINEMATIC_FX_BUDGET==16)
		b.step(.1);await process_frame
		scene.show_menu();await process_frame
	print("NATIVE_CINEMATIC_FX PASS real cast/damage and styled deterministic bounded particle geometry")
	quit()
