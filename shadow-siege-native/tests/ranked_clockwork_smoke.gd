extends SceneTree
func _initialize()->void:call_deferred("run")
func submit(d:SiegeRankedDuel,seat:int,op:String,args:Dictionary={})->bool:
	var body:=args.duplicate();body["op"]=op;body["seq"]=d.next_seq[seat]
	return d.submit(seat,body).ok
func fight(data:Dictionary,variant:bool=false)->SiegeRankedDuel:
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.CLOCKWORK_RULESET)
	for seat in range(2):
		assert(submit(d,seat,"move",{"x":6,"y":2}))
		for t in [[3,2,"spirit"],[4,2,"frost"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]]:
			d.advance_tick()
			var kind:String=t[2]
			if variant and seat==1:
				if t[0]==3 and t[1]==2:kind="frost"
				elif t[0]==4 and t[1]==2:kind="spirit"
			assert(submit(d,seat,"place",{"kind":kind,"x":t[0],"y":t[1]}))
	var started:Array[int]=[0,0]
	var poses:Dictionary={}
	var phases:Dictionary={}
	var cog_states:Dictionary={}
	var cog_poses:Dictionary={}
	var hour_phases:Dictionary={}
	var cog_break:=false
	var cog_active:=false
	var field=load("res://scripts/field.gd").new()
	var arena:=SiegeRankedArena.new();arena.setup(data,SiegeRankedDuel.CLOCKWORK_RULESET)
	var lobby:=SiegeRankedLobby.new();lobby.catalog=data;lobby.wave_forecast=Label.new();lobby.add_child(lobby.wave_forecast)
	var cog_tip_seen:=false
	for seat in range(2):assert(submit(d,seat,"ready"))
	for i in range(SiegeRankedDuel.MAX_TICKS):
		for seat in range(2):
			var b:=d.boards[seat]
			if b.phase=="build" and b.wave>started[seat]:
				started[seat]=b.wave
				if b.wave==1:assert(submit(d,seat,"place",{"kind":"flame","x":3,"y":3}))
				elif b.wave==2:
					assert(submit(d,seat,"place",{"kind":"thunder","x":7,"y":2}))
					assert(submit(d,seat,"upgrade",{"x":3,"y":2}))
				assert(submit(d,seat,"ready"))
		d.advance_tick()
		for seat in range(2):
			var snap:=d.state_for(seat)
			lobby.render_forecast(snap);cog_tip_seen=cog_tip_seen or lobby.wave_forecast.text.contains("COG GUARDED")
			for e in d.boards[seat].enemies:
				if e.type=="cog":
					for row in snap.enemies:
						if int(row.id)!=int(e.id):continue
						var guard:bool=d.boards[seat].cog_guarded(e)
						cog_active=cog_active or guard
						assert(row.cog_guarded==guard and arena.cog_guard_visual(row)==guard)
						var art:=arena.enemy_art("cog",float(row.progress))
						assert(art==field.enemy_walk_texture(e))
						cog_poses[field.enemy_walk_frame(e)]=true
						var key:="%d:%d"%[seat,int(e.id)]
						if cog_states.get(key,false) and not guard:cog_break=true
						cog_states[key]=guard
					continue
				if e.type=="hourglass":
					for row in snap.enemies:
						if int(row.id)!=int(e.id):continue
						var status:=d.boards[seat].hourglass_visual_state(e)
						assert(row.hourglass_fx==[status.phase,status.remaining] and arena.enemy_art("hourglass",float(row.progress),0.0,int(row.hourglass_pose))==field.hourglass_action_texture(e,d.boards[seat]))
						hour_phases[status.phase]=true
					continue
				if e.type!="chronarch":continue
				var pose:=SiegeBattle.chronarch_action_pose(e)
				for row in snap.enemies:
					if int(row.id)==int(e.id):
						var fx:Array=row.chrono_fx
						assert(fx==[float(e.chrono_charge),e.chrono_sources.size(),float(e.get("chrono_break_fx",0.0)),float(e.get("chrono_lock_fx",0.0))])
						var phase:=SiegeChronarchFX.phase(fx[0],fx[2],fx[3])
						if phase!="":phases[phase]=true
						if pose<0 or poses.has(pose):continue
						assert(int(row.chrono_pose)==pose)
						var art:=arena.enemy_art("chronarch",float(row.progress),float(row.shield),pose)
						assert(art==field.chronarch_action_texture(e) and art.get_size()==Vector2(896,896) and art.resource_path.ends_with("chronarch-ritual-%d.webp"%pose))
						poses[pose]=true
		if d.finished:break
	assert(poses.size()==4,str(poses))
	assert(cog_states.size()>0 and cog_active and cog_tip_seen and (not variant or cog_break) and cog_poses.size()==4)
	assert(hour_phases.has("idle") and hour_phases.has("slowed"));print("HOURGLASS REAL PHASES ",hour_phases)
	print("COG ACTUAL GUARD ",cog_active," break ",cog_break)
	assert(phases.has("charge") and phases.has("interrupted") and phases.has("locked"),str(phases))
	field.free();arena.free();lobby.free()
	return d
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var original:=data.duplicate(true)
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.CLOCKWORK_RULESET)
	var a:=d.boards[0];var b:=d.boards[1]
	assert(a.map==b.map and a.path==b.path and a.alternate_path==b.alternate_path and a.blocked_cells==b.blocked_cells and a.guardian_access==b.guardian_access)
	assert(a.gold==900 and b.gold==900 and a.path[0]!=a.alternate_path[0] and a.path[-1]==a.alternate_path[-1])
	for route in [a.path,a.alternate_path]:
		for i in range(route.size()):
			assert(not a.blocked_cells.has(Vector2i(route[i])))
			if i>0:assert(route[i].distance_to(route[i-1])==1.0)
	assert(SiegeRankedDuel.CLOCKWORK_RULESET in SiegeRankedServer.AVAILABLE_ARENAS)
	var actual:=fight(data)
	print("CLOCKWORK ACTUAL ",actual.result," interrupted ",actual.boards[0].chronolocks_broken," / ",actual.boards[1].chronolocks_broken)
	assert(actual.finished and actual.result.score_a==[3,10,30] and actual.result.score_b==[3,10,30] and actual.winner==-1 and actual.combat_ticks[0]==actual.combat_ticks[1])
	assert(actual.boards[0].chronolocks_broken==1 and actual.boards[1].chronolocks_broken==1 and data==original)
	var varied:=fight(data,true)
	print("CLOCKWORK VARIED ",varied.result," interrupted ",varied.boards[0].chronolocks_broken," / ",varied.boards[1].chronolocks_broken)
	assert(varied.finished and varied.result.score_a==[3,10,30] and varied.result.score_b==[3,10,30] and varied.result.reason=="combat_time" and varied.winner==0)
	assert(varied.boards[0].chronolocks_broken==1 and varied.boards[1].chronolocks_broken==2)
	print("NATIVE_CLOCKWORK PASS independent fair two-route arena, real Chronarch time locks stopped by three actual guardians, two lawful strategies, existing competitive rulesets untouched")
	quit()
