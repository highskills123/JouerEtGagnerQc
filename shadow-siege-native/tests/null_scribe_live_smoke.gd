extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,14,"normal","ren")
	b.configure_archive_trial()
	assert(b.towers.size()==2 and b.begin_wave())
	var poses:Dictionary={}
	var real_count:=0
	var pulses:=0
	var last_pulse:=false
	for i in range(12000):
		b.step(1.0/30.0)
		for e in b.enemies:
			if e.type!="nullscribe":continue
			var visual:=SiegeNullScribeFX.visual(e)
			poses[visual.pose]=true
			real_count=maxi(real_count,int(visual.count))
			if e.null_pulse>0 and not last_pulse:
				pulses+=1;assert(visual.pose==1 and visual.count>0)
			last_pulse=e.null_pulse>0
		if b.phase!="wave":break
	assert(b.phase=="won" and b.lives==4 and poses.size()==4 and real_count>=1 and pulses>=1)
	print("NATIVE_NULL_SCRIBE_LIVE PASS ordinary Archive Trial genuine marked ally cleanse and all four presentation phases, pulses=",pulses," count=",real_count)
	quit()
