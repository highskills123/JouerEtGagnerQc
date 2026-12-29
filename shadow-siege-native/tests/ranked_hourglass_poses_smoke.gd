extends SceneTree
func _initialize()->void:call_deferred("run")
func action(d:SiegeRankedDuel,op:String,fields:Dictionary={})->bool:
	var cmd:=fields.duplicate();cmd["seq"]=d.next_seq[0];cmd["op"]=op;return d.submit(0,cmd).ok
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.CLOCKWORK_RULESET)
	var b:=d.boards[0]
	var field=load("res://scripts/field.gd").new();field.battle=b
	var arena:=SiegeRankedArena.new();arena.setup(data,SiegeRankedDuel.CLOCKWORK_RULESET)
	var lobby:=SiegeRankedLobby.new();lobby.catalog=data;lobby.wave_forecast=Label.new();lobby.add_child(lobby.wave_forecast)
	# Real legal backline formation leaves the early lane clear enough
	# for the Hourglass dash before frost and tide interrupt it.
	assert(action(d,"move",{"x":8,"y":2}))
	for t in [[7,2,"frost"],[8,1,"spirit"],[9,1,"spirit"],[8,0,"prism"],[6,4,"tide"],[8,7,"spirit"],[9,7,"frost"]]:
		d.advance_tick();assert(action(d,"place",{"x":t[0],"y":t[1],"kind":t[2]}))
	assert(action(d,"ready"))
	var seen:Dictionary={}
	var started:=0
	var surging:Dictionary={}
	var interrupted:=false
	var forecast_seen:=false
	var charge_seen:=false
	var surge_seen:=false
	for i in range(SiegeRankedDuel.MAX_TICKS):
		if b.phase=="build" and b.wave>started:
			started=b.wave
			lobby.render_forecast(d.state_for(0))
			if started==1:
				assert(lobby.wave_forecast.text.contains("SPRITE ×1 • SLOW") and lobby.wave_forecast.text.contains("COG ×1 • MIX HITS"))
				assert(lobby.wave_forecast.tooltip_text.contains("35% repeat resistance") and lobby.wave_forecast.tooltip_text.contains("Hourglass Sprite"))
				forecast_seen=true
			assert(action(d,"ready"))
		d.advance_tick()
		var snap:=d.state_for(0)
		lobby.render_forecast(snap)
		charge_seen=charge_seen or lobby.wave_forecast.text.contains("SPRITE CHARGE")
		surge_seen=surge_seen or lobby.wave_forecast.text.contains("SPRITE DASH")
		for e in b.enemies:
			if e.type!="hourglass":continue
			var st:=b.hourglass_visual_state(e)
			for row in snap.enemies:
				if int(row.id)!=int(e.id):continue
				var pose:=SiegeHourglassFX.pose_for_phase(st.phase)
				assert(int(row.hourglass_pose)==pose and row.hourglass_fx==[st.phase,st.remaining])
				var t:=arena.enemy_art("hourglass",float(row.progress),0.0,pose)
				assert(t==field.hourglass_action_texture(e) and t.resource_path.ends_with("hourglass-sprite-action-%d.webp"%pose))
				seen[st.phase]=true
				if st.phase=="surge":surging[int(e.id)]=true
				if st.phase=="slowed" and surging.has(int(e.id)) and e.hour_counted:interrupted=true
		if b.phase in ["won","lost"]:break
	assert(b.phase=="won" and b.lives==10 and b.kills==30 and seen.size()==4 and interrupted and b.hourglass_stopped>0 and forecast_seen and charge_seen and surge_seen)
	field.free();arena.free();lobby.free()
	print("NATIVE_RANKED_HOURGLASS_POSES PASS actual four action phases and shared posed art, genuine charging/surging sprite slowed by a legal formation, perfect 10/10 win")
	quit()
