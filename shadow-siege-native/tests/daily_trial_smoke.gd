extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var seen:Dictionary={}
	var n:int=scene.daily_rotation_catalog().size()
	for day in range(n):
		var trial:Array=scene.daily_trial_for_day(20000+day)
		seen[int(trial[0])]=true
	assert(n==18 and seen.size()==n)
	var before:String=scene.campaign.export_backup()
	scene.show_training_hall();await process_frame
	var expected:Array=scene.daily_trial_for_day(scene.current_daily_day())
	assert(scene.daily_trial_id==int(expected[0]) and str(expected[1]) in scene.daily_trial_button.text)
	assert(scene.daily_trial_button.icon.get_width()==480 and scene.training_hall_buttons.size()==19)
	scene.daily_trial_button.pressed.emit();await process_frame
	assert(scene.training and scene.battle and scene.realm_index==scene.daily_trial_realm(int(expected[0])))
	assert(scene.battle.begin_wave() and scene.campaign.export_backup()==before)
	print("NATIVE_DAILY_TRIAL PASS local date rotates all 18 genuine fixed trials; real launch, no campaign reward or mutation")
	quit()
