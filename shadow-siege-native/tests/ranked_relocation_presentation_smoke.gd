extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data)
	var a:=SiegeRankedArena.new();a.setup(data);root.add_child(a);a.size=Vector2(690,552)
	var destination:=Vector2i(4,0)
	a.apply_snapshot(d.state_for(0))
	assert(d.submit(0,{"seq":0,"op":"move","x":destination.x,"y":destination.y}).ok)
	a.apply_snapshot(d.state_for(0))
	var route:Array=a.visible_relocation.route.duplicate(true)
	assert(route.size()>1)
	# A burst of genuine server snapshots before the first GPU draw.
	for i in range(20):
		d.advance_tick();a.apply_snapshot(d.state_for(0));a.advance_visible_relocation(.3)
	assert(a.state.hero.movement.is_empty() and a.state.hero.x==4 and a.state.hero.y==0)
	assert(a.relocation_remaining==SiegeBattle.HERO_RELOCATION_FX_TIME)
	var exact:=a.state.duplicate(true)
	var paths:Dictionary={}
	for i in range(4):
		var p:=a.projected_hero_movement(a.state.hero)
		assert(p.movement.route==route and p.movement.pose==i)
		var art:=a.move_art(p);assert(art!=null)
		paths[art.resource_path]=true
		# Until the pose was actually drawn, dropped frames cannot age it.
		a.advance_visible_relocation(.7);assert(a.projected_hero_movement(a.state.hero).movement.pose==i)
		a.relocation_drawn=true;a.advance_visible_relocation(.7)
	assert(paths.size()==4 and a.visible_relocation.is_empty() and a.state==exact)
	a.apply_snapshot(d.state_for(0));assert(a.visible_relocation.is_empty())
	assert(d.boards[0].gold==720 and d.combat_ticks[0]==0)
	# A later valid relocation has its own true event; spectator switch
	# must never carry the previous actor's motion to another board.
	assert(d.submit(0,{"seq":1,"op":"ready"}).ok)
	for i in range(100):
		if d.boards[0].hero_cd<=0 and d.boards[0].swing_frame()<0:break
		d.advance_tick()
	assert(d.submit(0,{"seq":2,"op":"move","x":3,"y":0}).ok)
	a.apply_snapshot(d.state_for(0));assert(not a.visible_relocation.is_empty())
	a.apply_snapshot(d.state_for(1));assert(a.visible_relocation.is_empty())
	a.queue_free();await process_frame
	print("NATIVE_RANKED_RELOCATION_PRESENTATION PASS actual accepted route survives expired snapshots before first draw; four distinct poses; unchanged authority; no duplicate or crossed spectator")
	quit()
