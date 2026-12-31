extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for role in ["ranger","arcanist"]:
		var m:=SiegeVanguardMatch.new(data,1);var b:=m.boards[0] as SiegeVanguardBoard
		assert(b.recruit(0,8,role) and b.begin_wave())
		b.spawn("shield");var e:=b.enemies[-1];e.progress=9.0
		var before:float=e.hp;var shield:float=e.shield
		b.advance_hero_combat(1.0/30.0)
		assert(b.arrows.is_empty() and b.ranged_launches==0 and b.fighters[0].shot_target==int(e.id))
		assert(SiegeVanguardProjection.snapshot(m,0).fighters[0].pose==0)
		for i in range(3):
			b.advance_hero_combat(1.0/30.0);assert(b.arrows.is_empty() and e.hp==before and e.shield==shield)
		assert(SiegeVanguardProjection.snapshot(m,0).fighters[0].pose==1)
		for i in range(2):b.advance_hero_combat(1.0/30.0)
		assert(SiegeVanguardProjection.snapshot(m,0).fighters[0].pose==2)
		assert(b.arrows.size()==1 and b.ranged_launches==1 and b.ranged_impacts==0 and b.fighter_hits==0)
		assert(e.hp==before and e.shield==shield)
		var flight:=b.arrows[0];var origin:Vector2=flight.origin;var first_target:Vector2=flight.target
		e.progress=9.4;b.update_arrows(.04)
		assert(flight.position!=origin and flight.target!=first_target and e.hp==before and e.shield==shield)
		var frame:=SiegeVanguardProjection.snapshot(m,0);assert(frame.projectiles.size()==1 and frame.projectiles[0].kind==("spirit" if role=="ranger" else "frost"))
		assert(SiegeVanguardWire.frame(frame,SiegeVanguardProjection.geometry(b)))
		b.update_arrows(.3)
		assert(b.arrows.is_empty() and b.ranged_impacts==1 and b.fighter_hits==1 and (e.hp<before or e.shield<shield))
		assert(b.attack_fx.any(func(fx):return fx.kind==("vanguard_arrow_impact" if role=="ranger" else "vanguard_arcane_impact")))
		b.launch_warrior_projectile(b.fighters[0],e,b.fighter_stats(role,1));e.hp=0
		b.update_arrows(.3)
		assert(b.ranged_launches==2 and b.ranged_impacts==1 and b.fighter_hits==1 and b.arrows.is_empty())
		b.spawn("scout");var second:=b.enemies[-1];second.progress=9.0
		b.fighters[0].cd=0.0;b.fighters[0].attack_fx=0.0;b.advance_hero_combat(1.0/30.0)
		assert(b.fighters[0].shot_target==int(second.id));b.fighters[0].hp=0;b.advance_hero_combat(.3)
		assert(b.fighters[0].shot_target==-1 and b.arrows.is_empty() and b.ranged_launches==2)
		print("VANGUARD_REAL_RANGED ",role," genuine draw, pose-two release, delayed impact, fallen-before-release cancelled")
	print("NATIVE_VANGUARD_PROJECTILE PASS actual moving arrows and arcane bolts, target tracking, single delayed impact")
	quit()
