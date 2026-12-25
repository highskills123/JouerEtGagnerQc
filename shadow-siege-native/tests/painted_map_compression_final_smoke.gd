extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	preload("res://tests/map_compression_probe.gd").check_group({"clockwork-bastion":2475636,"crystal-abyss":2459580,"void-citadel":2369424,"moon-district":2353272,"eclipse-throne":1943792})
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in range(25):
		scene.start(realm);await process_frame
		var f=scene.field
		assert(f.backdrop.get_size()==Vector2(1920,1536))
		var cfg:=ConfigFile.new()
		assert(cfg.load(f.backdrop_path+".import")==OK and cfg.get_value("params","compress/mode")==1)
	print("NATIVE_PAINTED_MAP_COMPRESSION_FINAL PASS all 25 real field backgrounds full dimensions and audited import settings")
	quit()
