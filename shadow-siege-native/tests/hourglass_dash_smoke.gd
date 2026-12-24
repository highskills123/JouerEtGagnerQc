extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,13)
	var surv=DATA.new(catalog,0);surv.configure_survival();assert("hourglass" in surv.wave_queue(34))
	b.wave=6
	assert(b.next_wave_intel().any(func(r):return r.type=="hourglass" and "slow" in r.tip))
	assert(b.begin_wave());b.queue.clear();b.spawn("hourglass");b.hero_attack_cd=100
	var e:Dictionary=b.enemies[0];var speed:float=catalog.enemies.hourglass.speed*b.difficulty.speed
	e.hour_cycle=3.3;assert(b.hourglass_charging(e))
	var prev:float=e.progress;b.step(0.1);assert(is_equal_approx(e.progress-prev,speed*0.1))
	e.hour_cycle=3.99;prev=e.progress;b.step(0.02)
	assert(b.hourglass_surging(e) and is_equal_approx(e.progress-prev,speed*1.65*0.02))
	e.slow=1.0;prev=e.progress;b.step(0.1)
	assert(not b.hourglass_surging(e) and b.hourglass_stopped==1 and is_equal_approx(e.progress-prev,speed*0.6*0.1))
	e.hour_cycle=3.99;b.step(0.02);assert(b.hourglass_stopped==1)
	e.slow=0.0;e.hour_cycle=3.99;b.step(0.02)
	assert(b.hourglass_surging(e))
	var hp:float=e.hp;b.tower_hit({"id":123,"type":"netter"},e,10.0)
	assert(is_equal_approx(hp-e.hp,15.0) and e.slow>0)
	b.step(0.02);assert(not b.hourglass_surging(e) and b.hourglass_stopped==1)
	print("NATIVE_HOURGLASS_DASH PASS warning, actual 65% dash, slow interruption, Netter and distinct count")
	quit()
