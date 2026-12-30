extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(d,14,"normal","yuki")
	b.configure_rune_trial();assert(b.towers.size()==2 and b.begin_wave())
	var cast_once:=false
	var poses:Dictionary={}
	var linked_ticks:=0;var reduced:=false;var blocked:=false
	for i in range(15000):
		if not cast_once and not b.enemies.is_empty():cast_once=b.cast(Vector2i(b.point(b.enemies[0]).round()))
		b.step(1.0/30.0)
		var view:=SiegeRuneLeechFX.link_state(b)
		for e in b.enemies:
			if e.type!="leech":continue
			var pose:=SiegeRuneLeechFX.pose_for(e,view,b.elapsed)
			poses[pose]=true
			if pose==3:blocked=true;assert(e.freeze>0 or e.silence>0)
		if view.active:
			linked_ticks+=1
			assert(int(view.source_id)==int(b.hero_leech_source().id) and view.source_point==b.point(b.hero_leech_source()))
			if view.recovering and view.recovery<1.0:reduced=true
		if b.phase!="wave":break
	assert(cast_once and b.phase=="lost" and poses.size()==4 and linked_ticks>0 and reduced and blocked)
	print("NATIVE_RUNE_LEECH_LIVE PASS actual Rune Watch with real skill cast, active drain, interruption, four visual states, linked_ticks=",linked_ticks)
	quit()
