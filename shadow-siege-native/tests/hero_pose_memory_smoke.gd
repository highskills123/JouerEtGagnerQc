extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for id in ["akira","yuki","ren","sora","aiko","mira","hana"]:
		scene.chosen_hero=id;scene.start(0);await process_frame
		var f=scene.field
		assert(f.active_pose_count()==4 and f.loaded_pose_hero==id)
		assert(f.hero_attack_texture()!=null)
		var counts=[f.AKIRA_SWING.size(),f.AKIRA_EMBER_SWING.size(),f.AKIRA_MOON_SWING.size(),f.AKIRA_SOLAR_SWING.size(),f.YUKI_CAST.size(),f.REN_STRIKE.size(),f.SORA_STRIKE.size(),f.AIKO_CAST.size(),f.MIRA_STRIKE.size(),f.HANA_CAST.size()]
		assert(counts.count(4)==1 and counts.count(0)==9)
		scene.show_menu();await process_frame
	print("NATIVE_HERO_POSE_MEMORY PASS exactly four selected animation textures loaded; seven hero choices stay valid")
	quit()
