extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var main=load("res://main.tscn").instantiate();root.add_child(main);await process_frame;main.set_process(false)
	var data:Dictionary=main.catalog
	var duel:=SiegeRankedDuel.new(data)
	var field=load("res://scripts/field.gd").new()
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(690,552)
	var board:=duel.boards[0];board.spawn("titan",1)
	var e:Dictionary=board.enemies[0]
	assert(main.enemy_portrait("titan")==field.TITAN_WALK_IDLE and main.enemy_preview_family("titan")=="titan" and "titan" in field.SHADOWED_ENEMIES)
	assert("titan" in field.needed_enemy_families(board.wave_queue(3)) and "titan_fractured" in field.needed_enemy_families(board.wave_queue(3)))
	assert(arena.enemy_extent("titan",50)>arena.enemy_extent("armor",50) and arena.enemy_extent("titan",50)>arena.enemy_extent("hound",50))
	var seen:Dictionary={}
	for i in range(4):
		e.progress=float(i)*.125
		var live:Dictionary=duel.state_for(0).enemies[0]
		var campaign:Texture2D=field.enemy_walk_texture(e);var ranked:=arena.enemy_art(live.kind,live.progress,live.shield)
		assert(campaign==ranked and ranked.get_size()==Vector2(768,768) and live.shield>0)
		assert(ranked.get_image().get_pixel(0,0).a==0.0)
		seen[ranked.resource_path]=true
	assert(seen.size()==4)
	e.shield=0.0
	assert(duel.state_for(0).enemies[0].shield==0.0)
	var fractured:Dictionary={}
	for i in range(4):
		e.progress=float(i)*.125
		var live:Dictionary=duel.state_for(0).enemies[0]
		var campaign:Texture2D=field.enemy_walk_texture(e);var ranked:=arena.enemy_art(live.kind,live.progress,live.shield)
		assert(campaign==ranked and ranked.get_size()==Vector2(768,768) and ranked.resource_path.contains("fractured"))
		assert(ranked.get_image().get_pixel(0,0).a==0.0 and not seen.has(ranked.resource_path))
		fractured[ranked.resource_path]=true
	assert(fractured.size()==4)
	field.free();arena.queue_free();main.combat_audio.stop_all();main.queue_free();await process_frame
	print("NATIVE_OBSIDIAN_TITAN PASS four original shielded and four fractured gait poses, persistent true shield state, larger silhouette, identical native and PvP art, Codex and wave prewarm")
	quit()
