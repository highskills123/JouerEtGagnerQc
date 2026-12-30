extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	# The exact ordinary first installed attempt: no extra guardians.
	var archive=DATA.new(d,14,"normal","ren");archive.configure_archive_trial()
	assert(archive.begin_wave());var null_poses:Dictionary={}
	for i in range(12000):
		archive.step(1.0/30.0)
		for e in archive.enemies:
			if e.type=="nullscribe":null_poses[SiegeNullScribeFX.visual(e).pose]=true
		if archive.phase!="wave":break
	assert(archive.phase=="won" and archive.lives==4 and null_poses.size()==4)
	# Exact six ordinary legal touch placements and only one build-phase
	# hero move; no mid-battle automation, altered health or cooldown.
	var ink=DATA.new(d,14,"normal","ren");ink.configure_ink_trial()
	for cell in [Vector2i(1,4),Vector2i(3,6),Vector2i(5,5),Vector2i(7,5),Vector2i(7,4),Vector2i(5,3)]:assert(ink.place(cell,"spirit"))
	assert(ink.move_hero(Vector2i(ink.path[5])) and ink.begin_wave());var ink_poses:Dictionary={}
	for i in range(12000):
		ink.step(1.0/30.0)
		for e in ink.enemies:
			if e.type=="ink":ink_poses[SiegeInkFX.visual(e).pose]=true
		if ink.phase!="wave":break
	assert(ink.phase=="won" and ink.lives==15 and ink.ink_veils_broken==4 and ink_poses.size()==4)
	# The UI skill target is the highest actual hit count, then nearest
	# to the first live enemy; use exactly that legitimate ordinary cast.
	var rune=DATA.new(d,14,"normal","yuki");rune.configure_rune_trial()
	assert(rune.begin_wave());var cast_once:=false;var leech_poses:Dictionary={};var recovering:=false
	for i in range(15000):
		if not cast_once and not rune.enemies.is_empty():
			var best:=0;var nearest:=INF;var tile:=Vector2i(-1,-1)
			for c in rune.skill_target_counts():
				var n:int=int(rune.skill_target_counts()[c]);var dist:float=rune.point(rune.enemies[0]).distance_to(Vector2(c))
				if n>best or (n==best and dist<nearest):best=n;tile=c;nearest=dist
			if best>0:cast_once=rune.cast(tile)
		rune.step(1.0/30.0)
		var view:=SiegeRuneLeechFX.link_state(rune)
		if view.active and view.recovering and view.recovery<1.0:recovering=true
		for e in rune.enemies:
			if e.type=="leech":leech_poses[SiegeRuneLeechFX.pose_for(e,view,rune.elapsed)]=true
		if rune.phase!="wave":break
	assert(cast_once and recovering and leech_poses.size()==4 and rune.phase=="lost")
	print("NATIVE_SUPPORT_ANDROID_FORMATION PASS exact ordinary Archive, perfect 15/15 Inkbreaker with four veils, real Rune Watch skill and active drain; all four actual states for each")
	quit()
