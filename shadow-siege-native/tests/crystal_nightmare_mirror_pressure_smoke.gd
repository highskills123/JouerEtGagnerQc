extends SceneTree
func _initialize()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var data=load("res://scripts/battle.gd")
	var b=data.new(d,9,"nightmare","yuki")
	var original:Dictionary=d.maps[9]
	for mode in ["normal","hard","siege"]:
		var stable=data.new(d,9,mode,"yuki")
		for number in range(1,17):assert(stable.wave_queue(number)==original.waveQueues[number-1])
	for number in range(1,14):assert(b.wave_queue(number)==original.waveQueues[number-1])
	for number in range(14,17):
		var queue:Array=b.wave_queue(number)
		assert(queue.size()==original.waveQueues[number-1].size() and queue.count("husk")>=2 and queue.count("warden")>=1)
	assert(b.wave_queue(16).count("empress")==1 and not "boss" in b.wave_queue(16))
	var plan=[[Vector2i(4,3),"nova"],[Vector2i(4,2),"thunder"],[Vector2i(5,2),"spirit"],[Vector2i(5,3),"frost"],[Vector2i(5,4),"flame"],[Vector2i(4,4),"nova"],[Vector2i(7,4),"spirit"],[Vector2i(7,5),"flame"],[Vector2i(7,3),"spirit"],[Vector2i(7,2),"sun"],[Vector2i(5,5),"spirit"],[Vector2i(4,5),"frost"],[Vector2i(2,3),"spirit"],[Vector2i(9,4),"spirit"],[Vector2i(9,5),"prism"]]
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
			if t.type=="spirit" and t.cell.x>=7:b.set_priority(t.cell,"first")
		if next==plan.size():
			for t in b.towers:b.upgrade(t.cell)
			for t in b.towers:b.upgrade(t.cell)
		if b.hero_cd<=0:b.move_hero(Vector2i(6,3))
		assert(b.begin_wave())
		for i in range(30000):
			if b.skill_cd<=0:
				var counts:Dictionary=b.skill_target_counts()
				var target:=Vector2i(-1,-1);var hits:=1
				for c in counts:
					if int(counts[c])>hits:hits=int(counts[c]);target=c
				if target.x>=0:b.cast(target)
			b.step(.05)
			if b.phase!="wave":break
		print("WAVE ",b.wave," ",b.phase," lives ",b.lives," gold ",b.gold," towers ",b.towers.size()," husks prevented ",b.husk_splits_prevented," guards ",b.reflections_defeated," boss ",b.mirror_defeated)
		if b.phase!="build":break
	assert(b.phase=="won" and b.wave==16 and b.lives==3 and b.mirror_defeated>=1 and b.reflections_defeated>=4)
	print("NATIVE_CRYSTAL_NIGHTMARE_MIRROR PASS earned-gold real 16-wave 3/10 clear, mirror escort pressure and actual final Empress defeated, other modes unchanged")
	quit()
