extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var f=load("res://scripts/field.gd").new()
	assert(f.chronarch_art==null and f.missing_enemy_frames(["chronarch"])==5)
	var d:=SiegeRankedDuel.new(scene.catalog,SiegeRankedDuel.CLOCKWORK_RULESET)
	var arena:=SiegeRankedArena.new();arena.setup(scene.catalog,SiegeRankedDuel.CLOCKWORK_RULESET);root.add_child(arena);arena.size=Vector2(690,552);await process_frame
	f.prepare_enemy_wave(["chronarch"])
	assert(f.chronarch_art!=null and f.missing_enemy_frames(["chronarch"])==0 and "chronarch" in f.SHADOWED_ENEMIES and scene.enemy_preview_family("chronarch")=="chronarch_charge")
	d.boards[0].spawn("chronarch",1)
	var live:Dictionary=d.state_for(0).enemies[0]
	var art:=arena.enemy_art(live.kind,float(live.progress),float(live.shield))
	assert(art==f.enemy_texture("chronarch") and art==scene.enemy_portrait("chronarch") and art.get_size()==Vector2(896,896))
	assert(art.get_image().get_pixel(0,0).a==0.0 and arena.enemy_extent("chronarch",60)>arena.enemy_extent("armor",60))
	assert(not SiegeRankedDuel.CLOCKWORK_RULESET in SiegeRankedServer.AVAILABLE_ARENAS)
	f.free();arena.queue_free();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_CHRONARCH_ART PASS original transparent painted portrait identical in Codex, campaign and fourth competitive renderer, lazy actual-wave preparation, larger boss silhouette")
	quit()
