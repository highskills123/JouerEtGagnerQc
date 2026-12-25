extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	for realm in range(5):assert(scene.campaign.record_win(realm,15,15))
	scene.chosen_difficulty="siege";scene.start(5);await process_frame
	var b=scene.battle
	for prior in [0,3,4,int(b.map.waves)-1]:
		b.wave=prior;b.phase="build";b.enemies.clear();b.queue.clear()
		var before:int=b.gold
		var forecast:Array[Dictionary]=b.next_wave_lane_pressure(b.next_wave_intel())
		assert(forecast.size()==2)
		scene.scout_button.pressed.emit();await process_frame
		assert(scene.scout_lane_cards.size()==2)
		for lane in range(2):
			assert(scene.scout_lane_cards[lane].hp.text.begins_with(str(roundi(forecast[lane].hp+forecast[lane].shield))))
		assert(b.phase=="build" and b.wave==prior and b.gold==before)
		scene.scout_dialog.confirmed.emit();await process_frame
		assert(b.begin_wave())
		var actual:Array[Dictionary]=[{"count":0,"hp":0.0,"shield":0.0,"bosses":0},{"count":0,"hp":0.0,"shield":0.0,"bosses":0}]
		for kind in b.queue:
			b.spawn(kind)
			var e:Dictionary=b.enemies[-1];var count:Dictionary=actual[e.lane]
			count.count+=1;count.hp+=e.hp;count.shield+=e.shield
			if kind in b.BOSS_TYPES:count.bosses+=1
		for lane in range(2):
			assert(actual[lane].count==forecast[lane].count and actual[lane].bosses==forecast[lane].bosses)
			assert(is_equal_approx(actual[lane].hp,forecast[lane].hp) and is_equal_approx(actual[lane].shield,forecast[lane].shield))
		assert(b.next_wave_lane_pressure(b.next_wave_intel()).is_empty())
	scene.show_menu();scene.chosen_difficulty="normal";scene.start(0);await process_frame
	assert(scene.battle.next_wave_lane_pressure(scene.battle.next_wave_intel()).is_empty())
	print("NATIVE_SCOUT_LANE_PRESSURE PASS exact real queued/spawned HP, shields, bosses and routes across four Siege waves; no build mutation or false single-lane pressure")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout;quit()
