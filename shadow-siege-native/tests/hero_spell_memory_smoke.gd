extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for id in ["akira","yuki","ren","sora","aiko","mira","hana"]:
		scene.chosen_hero=id;scene.start(0);await process_frame
		var f=scene.field
		var b=scene.battle
		assert(f.active_spell_count()==1 and f.loaded_spell_hero==id)
		assert(b.begin_wave());b.queue.clear();b.spawn("scout")
		var e:Dictionary=b.enemies[0];e.hp=1000;e.max_hp=1000
		assert(b.cast(Vector2i(b.point(e).round())) and e.hp<1000)
		var art:Texture2D=f.spell_art_texture(b.attack_fx[-1])
		assert(art and art.get_width()==768 and f.active_spell_count()==1)
		assert(f.spell_art_texture({"kind":"skill","hero_spell":"unrecognized"})==null)
		scene.show_menu();await process_frame
	print("NATIVE_HERO_SPELL_MEMORY PASS one selected full-resolution spell texture, seven real successful casts")
	quit()
