extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var main=load("res://main.tscn").instantiate();root.add_child(main);await process_frame;main.set_process(false)
	var data:Dictionary=main.catalog
	var duel:=SiegeRankedDuel.new(data)
	var field=load("res://scripts/field.gd").new()
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(690,552)
	var board:=duel.boards[0];board.spawn("warden",1);board.spawn("scout",1)
	var w:Dictionary=board.enemies[0];var e:Dictionary=board.enemies[1]
	assert(main.enemy_portrait("warden")==field.WARDEN_FLOAT_IDLE and main.enemy_preview_family("warden")=="warden" and "warden" in field.SHADOWED_ENEMIES)
	assert("warden" in field.needed_enemy_families(board.wave_queue(2)))
	var seen:Dictionary={}
	for i in range(4):
		w.progress=float(i)*.125;e.progress=w.progress+.2
		var snapshot:=duel.state_for(0);var live:Dictionary=snapshot.enemies[0]
		var campaign:Texture2D=field.enemy_walk_texture(w);var ranked:=arena.enemy_art(live.kind,live.progress,live.shield)
		assert(campaign==ranked and ranked.get_size()==Vector2(768,768))
		assert(snapshot.ward_links.size()==1 and snapshot.ward_links[0].from_id==w.id and snapshot.ward_links[0].to_id==e.id)
		assert(ranked.get_image().get_pixel(0,0).a==0.0)
		seen[ranked.resource_path]=true
	assert(seen.size()==4)
	w.freeze=1.0;assert(duel.state_for(0).ward_links.is_empty())
	w.freeze=0.0;w.ward_muted=1.0;assert(duel.state_for(0).ward_links.is_empty())
	w.ward_muted=0.0;e.progress=8.0;assert(duel.state_for(0).ward_links.is_empty())
	field.free();arena.queue_free();main.combat_audio.stop_all();main.queue_free();await process_frame
	print("NATIVE_LANTERN_WARDEN PASS original four transparent poses and genuine authoritative ward link/range/freeze/mute")
	quit()
