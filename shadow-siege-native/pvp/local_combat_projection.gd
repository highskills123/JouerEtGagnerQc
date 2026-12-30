class_name SiegeLocalCombatProjection
extends RefCounted
## Read-only local mode view of genuine existing native battle state.
static func hero_state(b:SiegeBattle)->Dictionary:
	var pose:=b.swing_frame();var face:=SiegeRankedDuel.hero_facing(b)
	var attacking:=pose>=0
	match b.hero_id:
		"ren":pose=b.ren_pose();face=int(b.ren_facing());attacking=pose>0
		"sora":pose=b.sora_pose();face=int(b.sora_facing());attacking=pose>0
		"aiko":pose=b.aiko_pose();face=int(b.aiko_facing());attacking=pose>0
		"mira":pose=b.mira_pose();face=int(b.mira_facing());attacking=pose>0
		"hana":pose=b.hana_pose();face=int(b.hana_facing());attacking=pose>0
	var state:Dictionary={"at":SiegeSharedProjection.coord(b.hero_cell),"hero_id":b.hero_id,"mode":"attack" if attacking else "idle","pose":pose if attacking else -1,"face":face}
	if not b.hero_relocation_fx.is_empty() and not attacking:
		var fx:=b.hero_relocation_fx
		state.mode="relocation";state.pose=clampi(floori((1.0-clampf(float(fx.time)/b.HERO_RELOCATION_FX_TIME,0,1))*4),0,3)
		state.face=-1 if fx.target.x<fx.origin.x else 1
		state["relocation_time"]=fx.time;state["relocation_route"]=[]
		for p in fx.get("route",[]):state.relocation_route.append(SiegeSharedProjection.coord(Vector2(p)))
	return state
static func ice_projectiles(b:SiegeBattle)->Array:
	var rows:Array=[]
	for shard in b.ice_shards:
		rows.append({"at":SiegeSharedProjection.coord(shard.position),"previous":SiegeSharedProjection.coord(shard.previous),"kind":"frost","target":SiegeSharedProjection.coord(shard.target),"origin":SiegeSharedProjection.coord(shard.origin),"hero_ice":true})
	return rows
static func snapshot(b:SiegeBattle)->Dictionary:
	var towers:Array=[]
	for t in b.towers:
		var pose:=SiegeSharedProjection.tower_pose(b,t)
		if b is SiegeElementalCovenantBattle and t.type=="cinderfrost":pose=(b as SiegeElementalCovenantBattle).draft_cast_pose(t)
		var row:Dictionary={"id":t.id,"owner":0,"cell":[int(t.cell.x),int(t.cell.y)],"kind":t.type,"level":t.level,"pose":pose,"face":SiegeRankedDuel.guardian_facing(b,t,pose)}
		if b is SiegeTimedGuardianBattle and (t.type in SiegeTimedGuardianBattle.TIMED_GUARDIANS or (b is SiegeElementalCovenantBattle and t.type=="cinderfrost")):row.face=(b as SiegeTimedGuardianBattle).draft_cast_face(t)
		var cue:Dictionary=b.guardian_cues.get(int(t.id),{})
		if not cue.is_empty():row["cue"]=[cue.kind,cue.time]
		towers.append(row)
	var enemies:Array=[]
	for e in b.enemies:
		var row:Dictionary={"id":e.id,"kind":e.type,"lane":int(e.get("lane",0)),"at":SiegeSharedProjection.coord(b.point(e)),"progress":e.progress,"hp":e.hp,"max_hp":e.max_hp,"shield":e.shield,"frozen":e.freeze>0.0}
		if b is SiegeElementalCovenantBattle and e.type=="concordance":row["concordance_ward"]=bool(e.get("concordance_ward",false));row["concordance_break_left"]=float(e.get("concordance_break_left",0.0))
		if e.type=="sovereign":
			var left:=float(e.jade_charge);row["ritual_left"]=left;row["ritual_pose"]=-1 if left<=0 else clampi(floori((1.0-clampf(left/2.6,0,1))*4),0,3)
		if e.type=="hourglass":row["action_pose"]=SiegeHourglassFX.pose_for_phase(str(b.hourglass_visual_state(e).get("phase","idle")))
		if e.type=="tempest":row["action_pose"]=SiegeBattle.tempest_action_pose(e)
		if e.type=="archivist":row["action_pose"]=int(SiegeArchivistFX.visual(e).pose)
		if b is SiegeAbyssalBattle and e.type=="prismoracle":
			row["abyssal_oracle"]=true;row["action_pose"]=(b as SiegeAbyssalBattle).oracle_pose(e);row["seal_left"]=e.oracle_charge;row["seal_sources"]=e.oracle_sources.size();row["seal_required"]=int(e.boss_phase)+1
		if (b is SiegeCrownbreakerBattle or b is SiegeElementalCovenantBattle) and e.type in SiegeCrownbreakerBattle.BOSSES:
			row["crown_boss"]=true
			match e.type:
				"tempest":
					row["charge_left"]=e.tempest_charge;row["charge_max"]=1.2;row["dash_left"]=e.tempest_dash;row["ground_left"]=float(e.get("tempest_ground_fx",0.0))
					row["dash_heading"]=SiegeSharedProjection.coord(SiegeTempestFX.route_direction(b.enemy_route(e),float(e.progress),Vector2.ONE))
				"sovereign":row["charge_left"]=e.jade_charge;row["charge_max"]=2.6
				"archivist":
					row["charge_left"]=e.study_charge;row["charge_max"]=3.2;row["charge_contacts"]=e.study_hits;row["charge_required"]=2
					row["study_state"]={"type":"archivist","hp":e.hp,"study_charge":e.study_charge,"study_recover":e.study_recover,"study_hits":e.study_hits,"boss_phase":e.boss_phase}
				"empress":
					row["action_pose"]=-1 if float(e.get("mirror_manifest_time",0.0))<=0 else clampi(floori((1.0-clampf(float(e.mirror_manifest_time)/SiegeBattle.MIRROR_MANIFEST_TIME,0.0,1.0))*4.0),0,3)
					row["ward_guards"]=b.mirror_guards(e).size()
				"chronarch":row["action_pose"]=SiegeBattle.chronarch_action_pose(e);row["charge_left"]=e.chrono_charge;row["charge_max"]=2.8;row["charge_contacts"]=e.chrono_sources.size();row["charge_required"]=3;row["chrono_break_left"]=float(e.get("chrono_break_fx",0.0));row["chrono_lock_left"]=float(e.get("chrono_lock_fx",0.0))
				"prismoracle":row["action_pose"]=(b as SiegeCrownbreakerBattle).oracle_pose(e) if b is SiegeCrownbreakerBattle else (b as SiegeElementalCovenantBattle).oracle_pose(e);row["charge_left"]=e.oracle_charge;row["charge_max"]=2.8;row["charge_contacts"]=e.oracle_sources.size();row["charge_required"]=int(e.boss_phase)+1
		enemies.append(row)
	var projectiles:Array=[]
	for arrow in b.arrows:projectiles.append({"at":SiegeSharedProjection.coord(arrow.position),"previous":SiegeSharedProjection.coord(arrow.previous),"kind":arrow.source.type,"target":SiegeSharedProjection.coord(arrow.target),"origin":SiegeSharedProjection.coord(arrow.origin)})
	projectiles.append_array(ice_projectiles(b))
	var effects:Array=[]
	for fx in b.attack_fx:
		var row:Dictionary={"origin":SiegeSharedProjection.coord(fx.origin),"target":SiegeSharedProjection.coord(fx.target),"kind":fx.kind,"color":fx.color.to_html(),"time":fx.time,"duration":fx.duration,"radius":fx.radius}
		if fx.has("loss"):row["loss"]=fx.loss
		if fx.kind=="covenant_link":row["school_from"]=str(fx.school_from);row["school_to"]=str(fx.school_to)
		if b.data.heroes.has(str(fx.get("hero_spell",""))):
			row["hero_spell"]=str(fx.hero_spell)
			var contacts:Array=[]
			for p in fx.get("hit_points",PackedVector2Array()):contacts.append(SiegeSharedProjection.coord(p))
			row["contacts"]=contacts
		effects.append(row)
	var defeats:Array=[]
	for fx in b.defeat_fx:
		var defeat:Dictionary={"id":fx.id,"kind":fx.type,"at":SiegeSharedProjection.coord(fx.position),"lane":int(fx.get("lane",0)),"time":fx.time,"duration":fx.duration,"boss":fx.boss}
		if fx.has("concordance_ward"):defeat["concordance_ward"]=fx.concordance_ward
		defeats.append(defeat)
	var arrivals:Array=[]
	for fx in b.boss_arrivals:arrivals.append({"id":fx.id,"kind":fx.type,"at":SiegeSharedProjection.coord(fx.position),"lane":int(fx.get("lane",0)),"time":fx.time})
	var gates:Array=[]
	for lane in range(2 if not b.alternate_path.is_empty() else 1):
		if b.gate_spawn_pulses.has(lane):gates.append([lane,b.gate_spawn_pulses[lane]])
	return {"seat":0,"towers":towers,"enemies":enemies,"projectiles":projectiles,"effects":effects,"defeats":defeats,"arrivals":arrivals,"gate_pulses":gates,"shrine_guardian":hero_state(b)}
