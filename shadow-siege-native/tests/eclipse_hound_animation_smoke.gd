extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var main=load("res://main.tscn").instantiate();root.add_child(main);await process_frame;main.set_process(false)
	var data:Dictionary=main.catalog
	var duel:=SiegeRankedDuel.new(data)
	var field=load("res://scripts/field.gd").new()
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(690,552)
	var board:=duel.boards[0];board.spawn("hound",1)
	var e:Dictionary=board.enemies[-1]
	assert(main.enemy_portrait("hound")==field.HOUND_WALK_IDLE and main.enemy_preview_family("hound")=="hound" and "hound" in field.SHADOWED_ENEMIES)
	assert("hound" in field.needed_enemy_families(board.wave_queue(2)))
	var seen:Dictionary={}
	for i in range(4):
		e.progress=float(i)*.125
		var live:Dictionary=duel.state_for(0).enemies[-1]
		var campaign:Texture2D=field.enemy_walk_texture(e)
		var ranked:=arena.enemy_art(live.kind,live.progress,live.shield)
		assert(campaign==ranked and ranked.get_size()==Vector2(768,768))
		var art:=ranked.get_image()
		assert(art.get_pixel(0,0).a==0.0 and art.get_used_rect().has_area())
		seen[ranked.resource_path]=true
	assert(seen.size()==4)
	field.free();arena.queue_free();main.combat_audio.stop_all();main.queue_free();await process_frame
	print("NATIVE_ECLIPSE_HOUND PASS four unique original transparent poses, actual campaign/ranked movement progress, Codex preview and wave prewarm")
	quit()
