extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	scene.start(33,true,false,null,false,true);await process_frame
	var f=scene.field
	var b:SiegeBattle=scene.battle
	assert(f.tempest_king_art==null and "tempest" in f.SHADOWED_ENEMIES)
	var actual_art:Texture2D=scene.enemy_portrait("tempest")
	assert(actual_art!=null and actual_art.resource_path.ends_with("tempest-king-painted.webp") and actual_art.get_size()==Vector2(896,896))
	var im:Image=actual_art.get_image()
	if im.is_compressed():assert(im.decompress()==OK)
	assert(im.get_pixel(0,0).a==0.0 and im.get_used_rect().size.y>800)
	var ranked:=SiegeRankedArena.new();ranked.setup(scene.catalog,SiegeRankedDuel.THUNDERFORGE_RULESET)
	root.add_child(ranked)
	assert(ranked.enemy_art("tempest",0)==actual_art and ranked.enemy_extent("tempest",64)>ranked.enemy_extent("titan",64))
	ranked.queue_free()
	assert(b.move_hero(Vector2i(8,3)))
	for t in [[3,2,"spirit"],[4,2,"frost"],[7,2,"spirit"],[7,3,"tide"],[4,4,"spirit"],[6,5,"frost"],[8,1,"prism"]]:assert(b.place(Vector2i(t[0],t[1]),t[2]))
	var observed:=false
	var grounding_visual:=false
	for wave in range(3):
		if wave==2:
			assert("tempest" in b.wave_queue(3));f.prepare_enemy_wave(b.wave_queue(3))
			assert(f.tempest_king_art==actual_art)
		assert(b.begin_wave())
		for i in range(5000):
			b.step(1.0/30.0)
			for e in b.enemies:
				if e.type=="tempest":
					var pose:=SiegeBattle.tempest_action_pose(e)
					assert(f.enemy_walk_texture(e)==(actual_art if pose<0 else f.enemy_pose_family("tempest_charge")[pose]))
					if SiegeTempestFX.phase(float(e.tempest_charge),float(e.tempest_dash),float(e.get("tempest_ground_fx",0.0)))=="grounded":grounding_visual=true
					observed=true
			if b.phase!="wave":break
		if wave==0:b.place(Vector2i(3,4),"flame")
		elif wave==1:
			b.place(Vector2i(9,3),"glacier");b.upgrade(Vector2i(7,2))
	assert(observed and grounding_visual and b.phase=="won" and b.tempest_grounded==2 and b.lives==10)
	scene.queue_free();await process_frame
	print("NATIVE_PAINTED_TEMPEST_KING PASS actual full native Thunderforge boss fight and Codex share original transparent high-detail art, ranked renderer ready, lazy wave preparation and genuine two groundings")
	quit()
