extends SceneTree
func _initialize()->void:call_deferred("run")
func command(m:SiegeCoopHeroMatch,seat:int,op:String,fields:Dictionary={})->Dictionary:
	var c:Dictionary={"op":op,"seq":m.next_seq[seat]}
	c.merge(fields)
	return m.submit(seat,c)
func play(data:Dictionary,heroes:Array[String],hard:bool)->void:
	var m:=SiegeCoopHeroMatch.new(data,heroes,hard);var b:=m.game;var n:=heroes.size()
	assert(not m.finished and m.frame(-1).is_empty())
	assert(not m.submit(0,{"op":"equip","seq":0,"kind":"edge","seat":1}).ok)
	assert(not m.submit(0,{"op":"equip","seq":0,"kind":"edge","gold":1000000}).ok)
	assert(not m.submit(0,{"op":"result","seq":0,"won":true}).ok and m.next_seq[0]==0)
	for i in range(n):
		assert(command(m,i,"equip",{"kind":"edge"}).ok and command(m,i,"equip",{"kind":"focus"}).ok)
		assert(m.frame(i).own.gold==40 and m.frame(i).heroes.size()==n)
		for row in m.frame(i).heroes:assert(not row.has("gold") and not row.has("gear"))
	assert(not m.submit(0,{"op":"equip","seq":0,"kind":"edge"}).ok and m.next_seq[0]==2)
	assert(command(m,0,"ready").ok)
	for i in range(12):m.advance_tick()
	assert(b.phase=="build" and not command(m,0,"equip",{"kind":"stride"}).ok)
	for i in range(1,n):assert(command(m,i,"ready").ok)
	m.advance_tick();assert(b.phase=="wave")
	var ice_seen:=false;var spells:Dictionary={};var frames_seen:=0
	for step in range(SiegeCoopHeroMatch.MAX_TICKS):
		if m.finished:break
		if b.phase=="build":
			for i in range(n):
				for kind in ["edge","focus","stride"]:command(m,i,"equip",{"kind":kind})
				assert(command(m,i,"ready").ok)
		elif not b.enemies.is_empty():
			var enemy:Dictionary=b.enemies[0]
			for other in b.enemies:
				if other.hp>0 and other.progress>enemy.progress:enemy=other
			var target:=Vector2i(b.point(enemy).round())
			for i in range(n):
				var own:Dictionary=m.frame(i).own
				assert(own.id==heroes[i])
				if own.move_cd<=0 and b.path_cells.has(target) and own.cell!=[target.x,target.y]:command(m,i,"move",{"x":target.x,"y":target.y})
				if own.skill_cd<=0 and (b.enemies.size()>=2 or b.wave>=4):command(m,i,"cast",{"x":target.x,"y":target.y})
		m.advance_tick()
		if step%3==0:
			var before:=b.seat_state(0);var f:=m.frame(n-1)
			assert(b.seat_state(0)==before and f.heroes.size()==n and f.own.id==heroes[-1])
			for row in f.heroes:assert(row.hero_id==heroes[int(row.owner)] and not row.has("gold"))
			for p in f.projectiles:
				if p.get("hero_ice",false):ice_seen=true
			for fx in f.effects:
				if fx.has("hero_spell"):spells[fx.hero_spell]=true
			frames_seen+=1
	assert(m.finished and m.result.won and m.result.waves==5 and m.result.lives>0 and m.result.kills>0)
	assert(ice_seen and spells.size()>=2 and frames_seen>100)
	var final:=m.result.duplicate(true)
	assert(not command(m,0,"cast",{"x":1,"y":4}).ok)
	m.advance_tick();assert(m.result==final)
	print("COOP MATCH ",n," actual seat commands and frames, ",m.result," spells ",spells.keys())
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duo:Array[String]=["akira","yuki"];var squad:Array[String]=["akira","yuki","ren","mira"]
	play(data,duo,false);play(data,squad,true)
	var invalid:Array[String]=["unknown","yuki"];assert(SiegeCoopHeroMatch.new(data,invalid).finished)
	print("NATIVE_COOP_HERO_MATCH PASS trusted seats, rejected forged/replayed actions, independent equipment, ready gate, real private projections and one genuine shared result")
	quit()
