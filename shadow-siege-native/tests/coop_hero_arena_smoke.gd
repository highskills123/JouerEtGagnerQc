extends SceneTree
func _initialize()->void:call_deferred("run")
func apply(arena:SiegeCoopHeroArena,m:SiegeCoopHeroMatch,seat:int)->void:
	assert(arena.apply_coop(m.frame(seat)))
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var ids:Array[String]=["akira","yuki","ren","mira"]
	var m:=SiegeCoopHeroMatch.new(data,ids,true);var b:=m.game
	var a:=SiegeCoopHeroArena.new();root.add_child(a);a.size=Vector2(690,620);await process_frame
	a.setup_echo();apply(a,m,1);await process_frame
	assert(a.extent==Vector2i(14,9) and a.terrain.art.get_size()==Vector2(1536,988) and a.terrain.routes[0]==PackedVector2Array(b.path))
	assert(a.state.seat==1 and a.state.heroes.size()==4 and a.state.shrine_guardian.hero_id=="yuki")
	for p in a.state.heroes:
		assert(a.actors.hero_texture(p).resource_path.contains(SiegeSharedActors.HERO_IDLE[p.hero_id]))
	assert(b.seat_move(1,Vector2i(2,4)));apply(a,m,1)
	assert(a.state.heroes[1].mode=="relocation" and a.state.heroes[1].at==a.state.heroes[0].at)
	assert(a.actors.hero_texture(a.state.heroes[1]).resource_path.contains("yuki-relocate"))
	for i in range(4):
		assert(m.submit(i,{"op":"equip","seq":0,"kind":"edge"}).ok)
		assert(m.submit(i,{"op":"ready","seq":1}).ok)
	m.advance_tick()
	var poses:Dictionary={};var spells:Dictionary={};var ice:=false
	for frame in range(2000):
		if not b.enemies.is_empty():
			var cell:=Vector2i(b.point(b.enemies[0]).round())
			for i in range(4):
				var own:=b.seat_state(i)
				if own.move_cd<=0 and b.path_cells.has(cell) and own.cell!=[cell.x,cell.y]:b.seat_move(i,cell)
				if own.skill_cd<=0 and poses.has(own.id):b.seat_cast(i,cell)
		m.advance_tick();apply(a,m,1)
		for p in a.state.heroes:
			if p.mode=="attack":
				assert(a.actors.hero_texture(p).resource_path.contains(str(SiegeSharedActors.HERO_ATTACK[p.hero_id])+"-"));poses[p.hero_id]=true
		for p in a.state.projectiles:
			if p.get("hero_ice",false):ice=true
		for fx in a.state.effects:
			if fx.has("hero_spell"):
				assert(a.actors.spell_texture(fx)!=null and not fx.contacts.is_empty());spells[fx.hero_spell]=true
		if poses.size()==4 and spells.size()==4 and ice:break
	assert(poses.size()==4 and spells.size()==4 and ice)
	a.set_zoom(1,Vector2(3,4));assert(a.zoom_index==1)
	await process_frame
	a.queue_free();await process_frame
	print("NATIVE_COOP_HERO_ARENA PASS actual four heroes, overlapping seats, genuine independent attack poses, actual Yuki projectiles and four spell contact textures")
	quit()
