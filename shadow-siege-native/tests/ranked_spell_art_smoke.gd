extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=SiegeRankedDuel.new(data)
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(690,552)
	arena.apply_snapshot(duel.state_for(0));assert(arena.hero_skill_fraction()<0.0)
	assert(duel.submit(0,{"seq":0,"op":"ready"}).ok)
	arena.apply_snapshot(duel.state_for(0));assert(arena.hero_skill_fraction()==1.0)
	var empty:=duel.submit(0,{"seq":1,"op":"cast","x":9,"y":7})
	assert(not empty.ok and duel.state_for(0).effects.is_empty())
	var board:=duel.boards[0];board.spawn("armor",0);board.spawn("shield",0)
	var before_ready:float=board.skill_cd
	var point:=board.point(board.enemies[0])
	var hit:=duel.submit(0,{"seq":2,"op":"cast","x":roundi(point.x),"y":roundi(point.y)})
	assert(hit.ok and board.skill_cd>before_ready)
	var state:=duel.state_for(0)
	arena.apply_snapshot(state);assert(is_zero_approx(arena.hero_skill_fraction()))
	var spell:Dictionary={}
	for fx in state.effects:
		if fx.get("hero_spell","")=="akira":spell=fx
	assert(not spell.is_empty() and spell.hit_total==2 and spell.contacts.size()==2 and spell.radius>0.0)
	assert(arena.ranked_spell_art(spell).get_width()>=512 and arena.DRAGON_RING_ART.get_width()>0)
	assert(arena.ranked_spell_art({"kind":"skill"})==null and is_equal_approx(arena.effect_alpha(spell),1.0))
	var original_life:float=arena.effect_alpha(spell)
	duel.advance_tick()
	arena.apply_snapshot(duel.state_for(0))
	var progress:=arena.hero_skill_fraction()
	assert(progress>0.0 and progress<1.0 and is_equal_approx(progress,1.0-float(board.skill_cd)/float(data.heroes.akira.cooldown)))
	for fx in duel.state_for(0).effects:
		if fx.get("hero_spell","")=="akira":assert(arena.effect_alpha(fx)<original_life)
	arena.apply_snapshot(state);await process_frame
	arena.queue_free();await process_frame
	print("NATIVE_RANKED_SPELL_ART PASS real rejected empty cast, real Dragon Slash hit contacts/cooldown, original art/ring, authoritative skill readiness and simulation-timed fade")
	quit()
