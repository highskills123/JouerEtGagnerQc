extends SceneTree
func _initialize()->void:call_deferred("run")
func encounter(data:Dictionary,kind:String,hero:String="akira")->SiegeCrownbreakerBattle:
	var b:=SiegeCrownbreakerBattle.new(data,hero);b.begin_wave();b.queue.clear();b.spawn(kind)
	var e:Dictionary=b.enemies[0];b.hit(e,e.max_hp*.46,1.0,true);b.update_boss(e,.01);return b
func row(b:SiegeCrownbreakerBattle)->Dictionary:return SiegeLocalCombatProjection.snapshot(b).enemies[0]
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var a:=SiegeCrownbreakerArena.new();root.add_child(a);a.size=Vector2(680,650);await process_frame
	var storm:=encounter(data,"tempest","yuki");a.setup_battle(storm);var actors:=a.actors as SiegeCrownbreakerActors;var e:Dictionary=storm.enemies[0]
	assert(actors.boss_vfx_phase(row(storm))=="charge")
	storm.update_boss(e,1.3);assert(actors.boss_vfx_phase(row(storm))=="dash")
	# Real path edge at the bend; no visual interpolation alters model.
	e.progress=3.5;assert(Vector2(row(storm).dash_heading[0],row(storm).dash_heading[1])==Vector2.DOWN);a.refresh_battle();await process_frame
	assert(storm.cast(Vector2i(storm.point(e).round())));storm.update_boss(e,.01)
	assert(actors.boss_vfx_phase(row(storm))=="grounded" and storm.tempest_grounded==1)
	a.refresh_battle();await process_frame
	var archive:=encounter(data,"archivist");a.setup_battle(archive);e=archive.enemies[0]
	assert(actors.boss_vfx_phase(row(archive))=="charge" and row(archive).study_state.study_hits==0)
	archive.update_boss(e,3.3);assert(actors.boss_vfx_phase(row(archive))=="sealed" and archive.hero_seal_time==4.0)
	a.refresh_battle();await process_frame
	var chrono:=encounter(data,"chronarch");a.setup_battle(chrono);e=chrono.enemies[0]
	assert(actors.boss_vfx_phase(row(chrono))=="charge")
	chrono.update_boss(e,2.9);assert(actors.boss_vfx_phase(row(chrono))=="locked")
	a.refresh_battle();await process_frame
	var jade:=encounter(data,"sovereign");a.setup_battle(jade);e=jade.enemies[0]
	assert(actors.boss_vfx_phase(row(jade))=="charge");a.refresh_battle();await process_frame
	jade.hit(e,e.max_hp*.09,1.0,true);jade.update_boss(e,.01)
	assert(jade.jade_rituals_broken==1 and SiegeLocalCombatProjection.snapshot(jade).effects.any(func(fx):return fx.kind=="jade_ritual_break"))
	a.refresh_battle();await process_frame
	var mirror:=encounter(data,"empress");a.setup_battle(mirror);e=mirror.enemies[0]
	for guard in mirror.mirror_guards(e):mirror.hit(guard,guard.max_hp*2,1.0,true)
	mirror.update_boss(e,.01)
	assert(e.boss_phase==2 and SiegeLocalCombatProjection.snapshot(mirror).effects.any(func(fx):return fx.kind=="mirror_ward_break"))
	a.refresh_battle();await process_frame
	a.queue_free();await process_frame
	print("NATIVE_CROWN_FX PASS actual charge/dash/grounding at route edge, actual sealed archive, real time lock, true jade and mirror ward breaks")
	quit()
