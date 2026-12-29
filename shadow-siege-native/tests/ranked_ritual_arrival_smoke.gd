extends SceneTree
func _initialize()->void:call_deferred("run")
func action(d:SiegeRankedDuel,op:String,fields:Dictionary={})->bool:
	var cmd:=fields.duplicate();cmd["seq"]=d.next_seq[0];cmd["op"]=op;return d.submit(0,cmd).ok
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for rules in [SiegeRankedDuel.CLOCKWORK_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET]:
		var clock:bool=rules==SiegeRankedDuel.CLOCKWORK_RULESET
		var kind:="chronarch" if clock else "tempest"
		var other:="tempest" if clock else "chronarch"
		var a:=SiegeRankedArena.new();a.setup(data,rules);root.add_child(a);a.size=Vector2(690,552);await process_frame
		var d:=SiegeRankedDuel.new(data,rules)
		a.apply_snapshot(d.state_for(0));await process_frame
		assert(a.active_ritual_arrivals().is_empty() and not d.state_for(0).has("ritual_arrivals"))
		var initial:Array=[[3,2,"frost"],[4,2,"spirit"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]] if clock else [[3,2,"spirit"],[4,2,"frost"],[7,2,"spirit"],[7,3,"tide"],[4,4,"spirit"],[6,5,"frost"],[8,1,"prism"]]
		assert(action(d,"move",{"x":6 if clock else 8,"y":2 if clock else 3}))
		for t in initial:
			d.advance_tick();assert(action(d,"place",{"x":t[0],"y":t[1],"kind":t[2]}))
		assert(action(d,"ready"))
		var started:=0
		var actual_ids:Dictionary={}
		var sound_ids:Dictionary={}
		var seen_expiry:=false
		for i in range(SiegeRankedDuel.MAX_TICKS):
			var b:=d.boards[0]
			if b.phase=="build" and b.wave>started:
				started=b.wave
				var snap:=d.state_for(0);a.apply_snapshot(snap)
				if started==1:assert(action(d,"place",{"x":3,"y":3 if clock else 4,"kind":"flame"}))
				elif started==2:
					assert(action(d,"place",{"x":7 if clock else 9,"y":2 if clock else 3,"kind":"thunder" if clock else "glacier"}))
					assert(action(d,"upgrade",{"x":3 if clock else 7,"y":2}))
				assert(action(d,"ready"))
			d.advance_tick()
			var own:=d.state_for(0);a.apply_snapshot(own)
			for event in a.active_ritual_arrivals():
				assert(event.kind==kind and float(event.time)>0.0)
				if not actual_ids.has(int(event.id)):
					var real:=false
					for e in b.enemies:
						if e.type==kind and int(e.id)==int(event.id) and int(e.lane)==int(event.lane):real=true
					assert(real)
					actual_ids[int(event.id)]=true
				for sound in own.sounds:
					if sound.kind=="boss_arrival":sound_ids[int(sound.id)]=true
			if not actual_ids.is_empty() and a.active_ritual_arrivals().is_empty():seen_expiry=true
			assert(not d.state_for(1).has("ritual_arrivals"))
			if b.phase in ["won","lost"]:break
		assert(actual_ids.size()==1 and sound_ids.size()==1 and seen_expiry and d.boards[0].phase=="won" and d.boards[0].lives==10)
		a.queue_free();await process_frame
	print("NATIVE_RANKED_RITUAL_ARRIVAL PASS actual unique Chronarch and Tempest spawn, own-seat gate/location/timing and exactly one sound, expiry, both legal perfect wins")
	quit()
