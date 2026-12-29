extends SceneTree
func _initialize()->void:call_deferred("run")
func place(d:SiegeRankedDuel,cell:Vector2i,kind:String)->void:
	d.advance_tick()
	assert(d.submit(0,{"op":"place","seq":d.next_seq[0],"x":cell.x,"y":cell.y,"kind":kind}).ok)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var d:=SiegeRankedDuel.new(scene.catalog,SiegeRankedDuel.THUNDERFORGE_RULESET)
	var f=load("res://scripts/field.gd").new()
	var a:=SiegeRankedArena.new();a.setup(scene.catalog,SiegeRankedDuel.THUNDERFORGE_RULESET);root.add_child(a)
	assert(scene.enemy_preview_family("tempest")=="tempest_charge" and "tempest_charge" in f.needed_enemy_families(d.boards[0].wave_queue(3)))
	assert(f.enemy_pose_cache.is_empty());f.prepare_enemy_wave(d.boards[0].wave_queue(3))
	var frames:Array[Texture2D]=f.enemy_pose_family("tempest_charge")
	var distinct:Dictionary={}
	for i in range(4):
		var tex:=frames[i]
		assert(tex.get_size()==Vector2(896,896) and tex==a.enemy_art("tempest",0,0,i))
		var img:=tex.get_image()
		if img.is_compressed():assert(img.decompress()==OK)
		assert(img.get_pixel(0,0).a==0.0 and img.get_used_rect().has_area())
		distinct[tex.resource_path]=true
	assert(distinct.size()==4)
	# Legal all-damage configuration: no slow/freeze, so the true boss
	# charges and dashes instead of being interrupted.
	for cell in [Vector2i(3,2),Vector2i(4,2),Vector2i(7,2),Vector2i(7,3),Vector2i(4,4),Vector2i(6,5)]:place(d,cell,"spirit")
	var started:=0
	assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
	var observed:Dictionary={}
	var dash_ticks:=0
	var fx_phases:Dictionary={}
	for i in range(SiegeRankedDuel.MAX_TICKS):
		var b:=d.boards[0]
		if b.phase=="build" and b.wave>started:
			started=b.wave
			if b.wave==1:place(d,Vector2i(8,1),"spirit")
			elif b.wave==2:place(d,Vector2i(3,4),"flame")
			assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
		d.advance_tick()
		var snap:=d.state_for(0)
		for e in b.enemies:
			if e.type!="tempest":continue
			var pose:=SiegeBattle.tempest_action_pose(e)
			if pose<0:continue
			assert(f.tempest_action_texture(e)==frames[pose])
			for row in snap.enemies:
				if row.id==e.id:
					assert(row.tempest_pose==pose and a.enemy_art(row.kind,row.progress,row.shield,row.tempest_pose)==frames[pose])
					var fx:Array=row.tempest_fx
					var kind:=SiegeTempestFX.phase(float(fx[0]),float(fx[1]),float(fx[2]))
					if not kind.is_empty():fx_phases[kind]=true
			observed[pose]=true
			if pose==2:dash_ticks+=1
		if b.phase in ["won","lost"]:break
	print("ACTUAL TEMPEST POSES ",observed.keys()," dash ticks ",dash_ticks)
	assert(observed.size()==4 and dash_ticks>0 and fx_phases.has("charge") and fx_phases.has("dash"))
	assert(SiegeTempestFX.route_direction([Vector2(1,1),Vector2(1,2)],0.2,Vector2(50,60))==Vector2.DOWN)
	f.free();a.queue_free();scene.queue_free();await process_frame
	print("NATIVE_TEMPEST_ACTION_ART PASS four distinct transparent original poses, actual charge/dash/recovery on legal competitive battle, identical rendered authoritative pose and Codex family")
	quit()
