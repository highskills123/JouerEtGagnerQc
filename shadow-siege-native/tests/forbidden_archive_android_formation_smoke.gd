extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const FX=preload("res://scripts/archivist_fx.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for sealed in [true,false]:
		var b=DATA.new(catalog,14,"normal","ren")
		b.configure_forbidden_archive_trial()
		for pos in [Vector2i(5,1),Vector2i(1,3),Vector2i(3,3),Vector2i(3,4),Vector2i(5,3),Vector2i(7,5),Vector2i(7,2),Vector2i(9,4),Vector2i(2,6)]:
			assert(b.place(pos,"spirit"))
		for pos in [Vector2i(9,2),Vector2i(7,7),Vector2i(0,2)]:
			assert(b.place(pos,"frost"))
		assert(b.gold==190)
		if sealed:assert(b.move_hero(Vector2i(0,7)))
		var actual_poses:Dictionary={}
		var actual_phases:Dictionary={}
		var boss_lanes:Dictionary={}
		for wave in range(2):
			assert(b.begin_wave())
			for i in range(16000):
				b.step(1.0/30.0)
				for e in b.enemies:
					if e.type in ["archivist","chronarch"]:boss_lanes[e.type]=e.lane
					if e.type=="archivist":
						var v:Dictionary=FX.visual(e)
						actual_poses[int(v.pose)]=true
						actual_phases[v.phase]=true
				if b.phase!="wave":break
			if wave==0:assert(b.phase=="build" and b.lives==12)
		assert(b.phase=="won" and b.lives==12 and b.chronolocks_broken==2 and boss_lanes=={"archivist":0,"chronarch":1})
		if sealed:
			assert(b.archive_seals_broken==0 and actual_phases.has("sealed") and actual_poses.size()==4)
		else:
			assert(b.archive_seals_broken==2 and actual_phases.has("broken"))
		print("NATIVE_FORBIDDEN_ANDROID_FORMATION ",sealed," 12/12 ",b.archive_seals_broken," ",b.chronolocks_broken," poses=",actual_poses.keys())
	print("NATIVE_FORBIDDEN_ANDROID_FORMATION PASS exact ordinary 12-guardian formation, all four actual ritual poses and separate perfect mastery without movement or priority shortcuts")
	quit()
