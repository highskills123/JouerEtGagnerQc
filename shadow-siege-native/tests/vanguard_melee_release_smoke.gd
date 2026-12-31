extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for role in ["vanguard","bulwark"]:
		var m:=SiegeVanguardMatch.new(data,1);var b:=m.boards[0] as SiegeVanguardBoard
		assert(b.recruit(0,8,role) and b.begin_wave());b.spawn("scout");var e:=b.enemies[-1];e.progress=8.4
		var before:float=e.hp
		b.advance_hero_combat(1.0/30.0)
		assert(b.fighter_hits==0 and e.hp==before and SiegeVanguardProjection.snapshot(m,0).fighters[0].pose==0)
		for i in range(3):b.advance_hero_combat(1.0/30.0);assert(e.hp==before and b.fighter_hits==0)
		for i in range(2):b.advance_hero_combat(1.0/30.0)
		assert(b.fighter_hits==1 and e.hp<before and SiegeVanguardProjection.snapshot(m,0).fighters[0].pose==2)
		assert(b.attack_fx.any(func(fx):return fx.kind==("vanguard_bash" if role=="bulwark" else "vanguard_strike")))
		b.spawn("scout");var target:=b.enemies[-1];target.progress=8.5;e.hp=0
		b.fighters[0].cd=0.0;b.fighters[0].attack_fx=0.0;b.advance_hero_combat(1.0/30.0)
		assert(b.fighters[0].shot_target==int(target.id))
		target.progress=15.0;b.advance_hero_combat(.3)
		assert(b.fighter_hits==1 and b.fighters[0].shot_target==-1)
	print("NATIVE_VANGUARD_MELEE_RELEASE PASS actual sword and shield contact occurs once at pose two, escaped target misses")
	quit()
