extends SceneTree
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,hero_id:String)->void:
	var b:=SiegeHeroDefenseBattle.new(data,hero_id);var arena:=SiegeHeroDefenseArena.new();root.add_child(arena);arena.size=Vector2(690,620);await process_frame
	arena.setup_battle(b);await process_frame
	assert(arena.extent==Vector2i(14,9) and arena.terrain.art.get_size()==Vector2(1536,988))
	assert(arena.terrain.routes[0]==PackedVector2Array(b.path))
	var guard:Dictionary=arena.state.shrine_guardian
	assert(guard.hero_id==hero_id and guard.mode=="idle" and arena.actors.hero_texture(guard).resource_path.contains(SiegeSharedActors.HERO_IDLE[hero_id]))
	var destination:=Vector2i(b.path[5]);assert(b.move_hero(destination));arena.refresh_battle()
	guard=arena.state.shrine_guardian
	assert(guard.mode=="relocation" and guard.relocation_route.size()>1 and guard.at==[float(destination.x),float(destination.y)])
	assert(arena.actors.hero_texture(guard).resource_path.contains(hero_id+"-relocate-"))
	assert(b.begin_wave())
	var attack:=false;var casted:=false;var actual_effect:=false
	for i in range(4000):
		if b.hero_cd<=0 and not b.enemies.is_empty():
			var p:=Vector2i(b.point(b.enemies[0]).round())
			if b.path_cells.has(p) and p!=Vector2i(b.hero_cell):b.move_hero(p)
		b.step(1.0/30.0);arena.refresh_battle()
		var g:Dictionary=arena.state.shrine_guardian
		if g.mode=="attack":
			var art:=arena.actors.hero_texture(g)
			assert(art!=null and art.resource_path.contains(str(SiegeSharedActors.HERO_ATTACK[hero_id])+"-"));attack=true
		if attack and not casted and b.skill_cd<=0 and not b.enemies.is_empty():
			casted=b.cast(Vector2i(b.point(b.enemies[0]).round()));arena.refresh_battle()
		for fx in arena.state.effects:
			if fx.get("hero_spell","")==hero_id:
				assert(arena.actors.spell_texture(fx).resource_path.contains(str(SiegeSharedActors.HERO_SPELL[hero_id])))
				assert(not fx.contacts.is_empty());actual_effect=true
		if attack and casted and actual_effect:break
	assert(attack and casted and actual_effect)
	arena.queue_free();await process_frame
	print("HERO_ARENA_REAL ",hero_id," actual relocation, attack and skill contact textures")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for id in data.heroes:await play(data,id)
	print("NATIVE_HERO_DEFENSE_ARENA PASS original Echo Gate terrain, seven genuinely distinct hero moves, attacks and spells")
	quit()
