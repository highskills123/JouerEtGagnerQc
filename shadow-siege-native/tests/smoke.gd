extends SceneTree
func _initialize()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(data,0)
	assert(data.maps.size()==25)
	assert(data.towers.size()>=33)
	assert(not b.place(Vector2i(0,2),"blade"))
	assert(b.place(Vector2i(1,1),"blade"))
	assert(not b.place(Vector2i(1,1),"blade"))
	assert(b.place(Vector2i(2,1),"frost"))
	assert(b.begin_wave())
	for i in range(30000):
		if b.phase!="wave":break
		b.step(0.05)
	assert(b.wave==1 and b.phase=="build")
	assert(b.kills>0 and b.lives>0)
	print("NATIVE_SIEGE_SMOKE PASS wave=",b.wave," kills=",b.kills," lives=",b.lives," gold=",b.gold)
	quit()
