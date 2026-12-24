extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	var path:="user://story-smoke-%s.json" % str(Time.get_ticks_usec())
	var campaign=load("res://scripts/campaign.gd").new(25,path)
	var on_finished:=func(won:bool):
		if won:campaign.record_win(0,b.lives,b.max_lives)
	b.battle_finished.connect(on_finished)
	assert(b.place(Vector2i(4,3),"spirit"))
	assert(b.place(Vector2i(2,3),"blade"))
	for wave in range(1,int(b.map.waves)+1):
		for cell in [Vector2i(5,3),Vector2i(4,4),Vector2i(5,4),Vector2i(4,2),Vector2i(7,2),Vector2i(5,2),Vector2i(7,3),Vector2i(8,2)]:
			if b.gold>=125:b.place(cell,"spirit")
		for t in b.towers:
			if b.gold>=300:b.upgrade(t.cell)
		assert(b.begin_wave())
		for tick in range(40000):
			if b.phase!="wave":break
			if b.skill_cd<=0 and not b.enemies.is_empty():
				b.cast(Vector2i(b.point(b.enemies[0]).round()))
			b.step(0.05)
		print("wave=",wave," lives=",b.lives," gold=",b.gold)
		if b.phase=="lost":break
	assert(b.phase=="won")
	assert(campaign.unlocked==2 and campaign.stars(0)>0)
	assert(load("res://scripts/campaign.gd").new(25,path).stars(0)==campaign.stars(0))
	print("NATIVE_STORY PASS first realm complete, stars=",campaign.stars(0))
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	b.battle_finished.disconnect(on_finished)
	quit()
