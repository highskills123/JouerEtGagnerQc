extends SceneTree
func _initialize()->void:
	var d=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var DATA=load("res://scripts/battle.gd")
	var b=DATA.new(d,8,"nightmare","yuki")
	var original:Dictionary=d.maps[8]
	for mode in ["normal","hard","siege"]:
		var stable=DATA.new(d,8,mode,"yuki")
		for number in range(1,17):assert(stable.wave_queue(number)==original.waveQueues[number-1])
	for number in range(1,14):assert(b.wave_queue(number)==original.waveQueues[number-1])
	for number in range(14,17):
		var queue:Array=b.wave_queue(number)
		assert(queue.size()==original.waveQueues[number-1].size() and queue.count("scarab")>=2)
	assert(b.wave_queue(16).count("sovereign")==1 and not "boss" in b.wave_queue(16))
	var plan=[[Vector2i(2,4),"nova"],[Vector2i(3,4),"thunder"],[Vector2i(3,5),"spirit"],[Vector2i(3,3),"frost"],[Vector2i(2,5),"flame"],[Vector2i(5,3),"nova"],[Vector2i(6,4),"spirit"],[Vector2i(6,5),"flame"],[Vector2i(5,4),"spirit"],[Vector2i(6,3),"sun"],[Vector2i(5,5),"spirit"],[Vector2i(5,6),"frost"],[Vector2i(8,3),"spirit"],[Vector2i(8,4),"spirit"],[Vector2i(9,4),"prism"]]
	var next:=0
	for wave in range(int(b.map.waves)):
		if wave>=3:
			for t in b.towers:
				if t.type in ["nova","thunder","spirit"] and t.level<2:b.upgrade(t.cell)
		while next<plan.size():
			var entry:Array=plan[next]
			if b.gold<int(d.towers[entry[1]].cost):break
			assert(b.place(entry[0],entry[1]));next+=1
		for t in b.towers:
			if t.type=="spirit" and t.cell.x>=6:b.set_priority(t.cell,"first")
		if next==plan.size():
			for t in b.towers:b.upgrade(t.cell)
			for t in b.towers:b.upgrade(t.cell)
		if b.hero_cd<=0:b.move_hero(Vector2i(4,4))
		assert(b.begin_wave())
		for i in range(30000):
			if b.skill_cd<=0:
				var counts:Dictionary=b.skill_target_counts()
				var target:=Vector2i(-1,-1);var hits:=1
				for e in b.enemies:
					if e.type=="sovereign" and e.jade_charge>0:
						target=Vector2i(b.point(e).round());break
				if target.x<0:
					for c in counts:
						if int(counts[c])>hits:hits=int(counts[c]);target=c
				if target.x>=0:b.cast(target)
			b.step(.05)
			if b.phase!="wave":break
		print("WAVE ",b.wave," ",b.phase," lives ",b.lives," gold ",b.gold," towers ",b.towers.size()," rituals ",b.jade_rituals_broken)
		if b.phase!="build":break
	assert(b.phase=="won" and b.wave==16 and b.lives==10 and b.jade_rituals_broken==4)
	print("NATIVE_JADE_NIGHTMARE_FINALE PASS actual earned-gold 16-wave perfect clear and four genuine rituals broken, other difficulties unchanged")
	quit()
