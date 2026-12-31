extends SceneTree
func _initialize()->void:call_deferred("run")
func actual_result(data:Dictionary,store:SiegeVanguardLadder,ids:Array,size:int,number:int,winner:int)->void:
	var m:=SiegeVanguardMatch.new(data,size)
	# The authoritative simulation sees a genuine abandoned side, not a
	# synthetic rating or injected result. Real combat is separately checked
	# by the six-wave and integrated ranked-network suites.
	for seat in range(size*2):
		if int(seat/size)!=winner:m.forfeit(seat)
	m.advance_tick()
	assert(m.finished and m.winner==winner and m.result.reason=="team_forfeit")
	assert(store.record_match("%032x"%number,ids,m).size()==size*2)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var identity:=SiegeRankedLadder.new("user://vg-standing-identities.json")
	var ids:Array=[]
	for i in range(36):ids.append(identity.register("Standing Player %02d"%i).id)
	var store:=SiegeVanguardLadder.new(identity,"user://vg-standing.json")
	var initial:=store.personal_standing(1,ids[0])
	assert(initial.position==0 and initial.population==0 and initial.played==0 and initial.remaining==150)
	for i in range(18):actual_result(data,store,ids.slice(i*2,i*2+2),1,i+1,0)
	# A real streak beyond the six-row recent display.
	for i in range(6):actual_result(data,store,[ids[0],ids[i*2+2]],1,100+i,0)
	var streak:=store.personal_standing(1,ids[0])
	assert(streak.position==1 and streak.population==36 and streak.played==7 and streak.streak==7 and streak.best_streak==7)
	assert(store.personal_history(1,ids[0]).size()==6)
	assert(streak.remaining==1150-int(store.profile(1,ids[0]).rating))
	var all:=store.leaderboard(1,100)
	var below:=all[35]
	var below_id:=str(ids.filter(func(id):return identity.public_profile(id).name==below.name)[0])
	var top:=store.leaderboard(1,30)
	var outside:=store.personal_standing(1,below_id)
	assert(outside.position==36 and outside.population==36 and outside.played>=1)
	assert(SiegeVanguardLabClient.valid_personal_standing(outside,store.profile(1,below_id),top))
	var wrong:=outside.duplicate();wrong.position=4
	assert(not SiegeVanguardLabClient.valid_personal_standing(wrong,store.profile(1,below_id),top))
	wrong=outside.duplicate();wrong.remaining+=1
	assert(not SiegeVanguardLabClient.valid_personal_standing(wrong,store.profile(1,below_id),top))
	actual_result(data,store,[ids[0],ids[1]],1,200,1)
	var lost:=store.personal_standing(1,ids[0])
	assert(lost.streak==-1 and lost.best_streak==7 and lost.played==8)
	var unplayed:=store.personal_standing(2,ids[0])
	assert(unplayed.position==0 and unplayed.population==0 and unplayed.played==0)
	actual_result(data,store,ids.slice(0,4),2,201,0)
	assert(store.personal_standing(2,ids[0]).population==4 and store.personal_standing(2,ids[0]).played==1)
	assert(store.personal_standing(4,ids[0]).position==0)
	var replay:=SiegeVanguardLadder.new(identity,store.path)
	assert(replay.healthy and replay.personal_standing(1,ids[0])==lost and replay.personal_standing(2,ids[0])==store.personal_standing(2,ids[0]))
	assert(replay.modes==store.modes and identity.matches.is_empty())
	assert(SiegeVanguardLadder.promotion_target(1149).remaining==1 and SiegeVanguardLadder.promotion_target(1150).next_tier=="GOLD")
	assert(SiegeVanguardLadder.promotion_target(1900).remaining==0)
	print("VANGUARD_STANDING PASS actual 36-participant isolated ladder, outside top 30 rank, seven-win streak beyond recent window, durable replay, promotion targets, mode separation, tamper rejection")
	quit()
