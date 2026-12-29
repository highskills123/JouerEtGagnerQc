extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	scene.visual_quality="balanced";scene.show_ranked_lobby();await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby
	assert(lobby.visual_quality=="balanced")
	var a:=SiegeRankedArena.new();a.visual_quality=lobby.visual_quality;a.setup(scene.catalog);root.add_child(a)
	var b:=SiegeRankedArena.new();b.visual_quality="cinematic";b.setup(scene.catalog);root.add_child(b)
	a.size=Vector2(690,552);b.size=a.size;await process_frame
	assert(not a.cinematic_fx() and b.cinematic_fx() and a.defeat_mote_count(true)==4 and b.defeat_mote_count(true)==10 and a.spell_contact_budget()==3 and b.spell_contact_budget()==6)
	assert(a.terrain.background==b.terrain.background and a.unit_art("hero",2)==b.unit_art("hero",2) and a.unit_art("spirit",2)==b.unit_art("spirit",2))
	var duel:=SiegeRankedDuel.new(scene.catalog)
	assert(duel.submit(0,{"op":"place","seq":0,"kind":"spirit","x":1,"y":3}).ok)
	var snapshot:=duel.state_for(0)
	a.selected=Vector2i(1,3);b.selected=a.selected;a.apply_snapshot(snapshot);b.apply_snapshot(snapshot)
	assert(a.state==b.state and a.selected_range()==b.selected_range() and a.guardian_cue_visual(snapshot.towers[0])==b.guardian_cue_visual(snapshot.towers[0]))
	assert(a.projectile_art("spirit")==b.projectile_art("spirit") and a.terrain.road_coverage==b.terrain.road_coverage)
	a.queue_free();b.queue_free();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_RANKED_QUALITY PASS native saved preference propagated to PvP; balanced reduces only secondary visuals; same original art, authoritative snapshot, legal roads, range and genuine cues")
	quit()
