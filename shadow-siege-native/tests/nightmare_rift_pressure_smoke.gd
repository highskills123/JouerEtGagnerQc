extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var Battle=load("res://scripts/battle.gd")
	for realm in [0,19,20,21,22,23,24]:
		for mode in ["normal","hard","siege","nightmare"]:
			var b=Battle.new(catalog,realm,mode,"ren")
			var number:int=b.map.waves
			var raw:Array=b.map.waveQueues[number-1].duplicate()
			var q:Array=b.wave_queue(number)
			assert(q.size()==raw.size() and b.map.waveQueues[number-1]==raw)
			if mode=="nightmare" and realm>=20:
				assert(q.count("riftduelist")==mini(2,raw.count("shield")))
				assert(not "riftduelist" in b.wave_queue(number-2))
				for i in range(q.size()):
					if q[i]!=raw[i]:assert(raw[i]=="shield" and q[i]=="riftduelist")
			else:assert(q==raw)
	var b=Battle.new(catalog,24,"nightmare","ren")
	b.wave=int(b.map.waves)-1;assert(b.begin_wave())
	var found:=false
	for i in range(1600):
		b.step(.05)
		for e in b.enemies:
			if e.type=="riftduelist":found=true
		if found or b.phase!="wave":break
	assert(found and b.phase=="wave")
	print("NATIVE_NIGHTMARE_RIFT_PRESSURE PASS exact optional late queue replacements, original other difficulties, actual Rift spawn, unchanged counts and boss positions")
	quit()
