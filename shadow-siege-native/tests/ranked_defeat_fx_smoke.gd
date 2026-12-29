extends SceneTree
func _initialize()->void:call_deferred("run")
func put(d:SiegeRankedDuel,cell:Vector2i,kind:String)->void:
	assert(d.submit(0,{"op":"place","seq":d.next_seq[0],"x":cell.x,"y":cell.y,"kind":kind}).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.THUNDERFORGE_RULESET)
	var a:=SiegeRankedArena.new();a.setup(data,SiegeRankedDuel.THUNDERFORGE_RULESET);root.add_child(a);a.size=Vector2(690,552);await process_frame
	for t in [[3,2,"spirit"],[4,2,"frost"],[7,2,"spirit"],[7,3,"tide"],[4,4,"spirit"],[6,5,"frost"],[8,1,"prism"]]:
		# Server limit six actions per tick; natural separate construction.
		put(d,Vector2i(t[0],t[1]),t[2]);d.advance_tick()
	assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
	assert(d.submit(1,{"op":"ready","seq":d.next_seq[1]}).ok)
	var started:=[]
	var seen:Dictionary={};var boss_seen:=false
	for i in range(SiegeRankedDuel.MAX_TICKS):
		var b:=d.boards[0]
		if b.phase=="build" and b.wave not in started and b.wave>0:
			started.append(b.wave)
			if b.wave==1:put(d,Vector2i(3,4),"flame")
			if b.wave==2:
				put(d,Vector2i(9,3),"glacier")
				assert(d.submit(0,{"op":"upgrade","seq":d.next_seq[0],"x":7,"y":2}).ok)
			assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
		d.advance_tick()
		for seat in range(2):
			var board:=d.boards[seat]
			var snap:=d.state_for(seat)
			var ghosts:Array=snap.get("defeats",[])
			assert(ghosts.size()<=SiegeRankedDuel.PVP_DEFEAT_LIMIT)
			for row in ghosts:
				var g:=a.defeat_visual(row)
				assert(not g.is_empty())
				var real:Dictionary={}
				for x in board.defeat_fx:
					if int(x.id)==g.id:real=x;break
				assert(not real.is_empty() and real.type==g.kind and Vector2(g.x,g.y)==real.position and g.boss==real.boss and is_equal_approx(g.alpha,float(real.time)/float(real.duration)))
				for enemy in snap.enemies:assert(int(enemy.id)!=g.id)
				if seat==0:seen[g.id]=true;boss_seen=boss_seen or g.kind=="tempest" and g.boss
		if d.finished:break
	assert(boss_seen and seen.size()>10 and d.boards[0].phase=="won" and d.boards[0].kills==30)
	assert(a.defeat_visual([]).is_empty())
	a.queue_free();await process_frame
	print("NATIVE_RANKED_DEFEAT_FX PASS real legal Forge fight, actual killed foes and final Tempest death, exact authoritative location/time and living roster exclusion, bounded seat-isolated visuals")
	quit()
