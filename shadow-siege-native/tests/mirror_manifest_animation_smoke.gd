extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(9,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(scene.mirror_trial and "mirror_charge" in f.needed_enemy_families(["empress"]))
	assert(b.begin_wave())
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="empress"):break
	var empress:Dictionary={}
	for e in b.enemies:
		if e.type=="empress":empress=e;break
	assert(not empress.is_empty() and f.mirror_manifest_pose(empress)==-1)
	assert(f.mirror_manifest_texture(empress)==f.enemy_texture("empress"))
	b.hit(empress,empress.max_hp*.45,1.0,true);b.update_boss(empress,.01)
	assert(b.mirror_guards(empress).size()==2 and is_equal_approx(empress.mirror_manifest_time,SiegeBattle.MIRROR_MANIFEST_TIME))
	var textures:Array[Texture2D]=[]
	for pose in range(4):
		assert(f.mirror_manifest_pose(empress)==pose)
		var art:Texture2D=f.mirror_manifest_texture(empress)
		assert(art.get_size()==Vector2(768,768) and not textures.has(art))
		textures.append(art)
		b.update_boss(empress,.41)
	assert(f.mirror_manifest_pose(empress)==3 and b.mirror_guards(empress).size()==2)
	for guard in b.mirror_guards(empress):b.hit(guard,guard.max_hp*2,1.0,true)
	b.update_boss(empress,.01)
	assert(empress.boss_phase==2 and f.mirror_manifest_pose(empress)==-1 and empress.mirror_manifest_time==0)
	assert(scene.enemy_preview_family("empress")=="mirror_charge")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_MIRROR_MANIFEST PASS original four distinct poses triggered by actual HP threshold and real linked reflections, ward break restores idle")
	quit()
