extends SceneTree
func _initialize()->void:call_deferred("run")
func place(d:SiegeRankedDuel,x:int,y:int,kind:String)->bool:
	return d.submit(0,{"op":"place","seq":d.next_seq[0],"x":x,"y":y,"kind":kind}).ok
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data)
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena)
	await process_frame
	for t in [[4,2,"spirit"],[5,2,"frost"],[7,2,"tide"],[7,0,"spirit"],[2,3,"blade"],[4,3,"prism"]]:assert(place(d,t[0],t[1],t[2]))
	d.advance_tick()
	assert(d.submit(0,{"op":"priority","seq":d.next_seq[0],"x":4,"y":3,"priority":"support"}).ok)
	assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
	var started:=0
	var linked:=false
	var suppressed:=false
	var shattered:=false
	var fractured:=false
	var fx_seen:Dictionary={}
	for i in range(SiegeRankedDuel.MAX_TICKS):
		var b:=d.boards[0]
		if b.phase=="build" and b.wave>started:
			started=b.wave
			if b.wave==1:
				assert(place(d,5,3,"flame"))
			elif b.wave==2:
				assert(place(d,8,2,"glacier"));assert(d.submit(0,{"op":"upgrade","seq":d.next_seq[0],"x":7,"y":0}).ok)
			assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
		d.advance_tick()
		var snap:=d.state_for(0)
		arena.apply_snapshot(snap)
		if not arena.titan_shatters.is_empty():shattered=true
		for fx in snap.effects:fx_seen[fx.kind]=int(fx_seen.get(fx.kind,0))+1
		for e in snap.enemies:
			if e.kind=="titan" and float(e.shield)<=0.0 and arena.enemy_art(e.kind,float(e.progress),float(e.shield)).resource_path.contains("titan-fractured"):fractured=true
			if e.kind!="warden":continue
			var status:=arena.warden_visual(e)
			var actual_links:=0
			for link in snap.ward_links:
				if int(link.from_id)==int(e.id):actual_links+=1
			if status.status=="linked":
				assert(e.ward_state=="active" and status.count==actual_links and actual_links>0)
				linked=true
			if status.status in ["muted","frozen"]:
				assert(e.ward_state==status.status and actual_links==0 and status.count==0)
				if status.status=="muted":suppressed=true
		if b.phase in ["won","lost"]:break
	print("ACTUAL WARD STATUS ",linked," ",suppressed," ",d.boards[0].phase," ",d.boards[0].lives)
	assert(linked and suppressed and shattered and fractured and d.boards[0].phase=="won")
	for kind in ["prism_beam","tide_pulse","glacier_strike"]:assert(int(fx_seen.get(kind,0))>=6,str(fx_seen))
	print("ACTUAL GUARDIAN EFFECT TICKS ",fx_seen)
	arena.queue_free();await process_frame
	print("NATIVE_PVP_WARDEN_STATUS PASS real competitive wave ward links, true Prism suppression removes links and changes visual state, true Titan shield shatter, actual legal victory")
	quit()
