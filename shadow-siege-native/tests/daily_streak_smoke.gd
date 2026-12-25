extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var day:int=20000
	while int(scene.daily_trial_for_day(day)[0])!=28:day+=1
	var stable:String=scene.campaign.export_backup()
	assert(scene.daily_record.streak(day)==0)
	scene.start_daily_trial(day);await process_frame
	var b=scene.battle;assert(scene.daily_run_day==day and scene.daily_run_trial==28)
	for pair in [[Vector2i(4,2),"spirit"],[Vector2i(5,2),"frost"],[Vector2i(7,2),"tide"],[Vector2i(7,0),"prism"],[Vector2i(2,3),"blade"],[Vector2i(4,3),"spirit"]]:assert(b.place(pair[0],pair[1]))
	for w in range(3):
		assert(b.begin_wave())
		for i in range(10000):
			b.step(.05)
			if b.phase!="wave":break
		if b.phase!="build":break
		if w==0:
			assert(b.place(Vector2i(5,3),"flame"))
			assert(b.place(Vector2i(8,0),"spirit") or b.gold<125)
		elif w==1:
			assert(b.place(Vector2i(8,2),"glacier"));b.upgrade(Vector2i(7,0))
	assert(b.phase=="won" and b.lives==10 and scene.daily_record.completed(day) and scene.daily_record.perfect(day))
	assert(scene.daily_record.streak(day)==1 and scene.daily_run_day==-1)
	assert(scene.campaign.export_backup()==stable)
	var journal=load("res://scripts/daily_record.gd").new()
	assert(journal.completed(day) and journal.streak(day+1)==1 and journal.streak(day+2)==0)
	assert(journal.record_success(day,28,3,10) and journal.days.size()==1 and journal.perfect(day))
	assert(not journal.record_success(day,29,10,10))
	assert(journal.record_success(day+1,29,8,10) and journal.streak(day+1)==2)
	assert(journal.record_success(day+1,29,10,10) and journal.days.size()==2 and journal.perfect(day+1))
	scene.start(28,true);assert(scene.daily_run_day==-1)
	print("NATIVE_DAILY_STREAK PASS real successful three-wave daily challenge, local record and streak, no duplicate or campaign mutation")
	quit()
