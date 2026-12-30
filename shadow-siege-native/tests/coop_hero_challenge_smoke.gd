extends SceneTree
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,n:int,active:bool)->Dictionary:
	var p:=SiegeCoopHeroPractice.new(data,"yuki",n,true);var b:=p.match_game.game
	for frame in range(12000):
		if p.match_game.finished:break
		if b.phase=="build":
			if active:
				for kind in ["edge","focus","stride"]:p.human("equip",{"kind":kind})
			p.human("ready")
		elif active and not b.enemies.is_empty():
			var target:Dictionary=b.enemies[0]
			for e in b.enemies:
				if e.progress>target.progress:target=e
			var cell:=Vector2i(b.point(target).round())
			var own:=b.seat_state(0)
			if own.move_cd<=0 and b.path_cells.has(cell) and own.cell!=[cell.x,cell.y]:p.human("move",{"x":cell.x,"y":cell.y})
			if own.skill_cd<=0 and (b.enemies.size()>=2 or b.wave>=4):p.human("cast",{"x":cell.x,"y":cell.y})
		else:pass
		p.step()
	assert(p.match_game.finished)
	return p.match_game.result
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for n in [2,4]:
		var idle:=play(data,n,false);var active:=play(data,n,true)
		assert(active.won and int(active.lives)>int(idle.lives) and int(active.kills)>int(idle.kills))
		if n==2:assert(not idle.won)
		else:assert(int(idle.lives)<=int(idle.max_lives)/2)
		print("HEROIC_COOP_TACTICAL ",n," human active ",active," idle ",idle)
	print("NATIVE_COOP_HERO_CHALLENGE PASS stationed allies, stronger faster real Heroic enemies, active human improves real outcome for 2 and 4")
	quit()
