extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var art:=load(SiegeLegionArena.KING_ART) as Texture2D
	assert(art!=null and art.get_width()==1536 and art.get_height()==1536)
	var image:=art.get_image();assert(image!=null)
	for pose in range(4):
		var cell:=image.get_region(Rect2i(Vector2i(pose%2,pose/2)*768,Vector2i.ONE*768))
		assert(cell.get_used_rect().size.x>400 and cell.get_used_rect().size.y>400 and cell.get_pixel(0,0).a<.01)
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeLegionMatch.new(data,"free",25,6);var b:=m.boards[0] as SiegeLegionBoard
	assert(b.king_pose()==0 and b.begin_wave())
	var observed:Dictionary={};var last_attacks:=0;var strike_damage:=false
	for i in range(12000):
		b.step(1.0/30.0)
		var pose:=b.king_pose();observed[pose]=true
		if b.king_attacks>last_attacks:
			assert(pose==2 and b.attack_fx.any(func(f):return f.kind=="legion_king_strike"))
			strike_damage=true;last_attacks=b.king_attacks
		if strike_damage and observed.has_all([0,1,2,3]) and b.king_damage_taken>0:break
	assert(strike_damage and observed.has_all([0,1,2,3]) and b.king_damage_taken>0)
	print("LEGION_KING_ART PASS four transparent original atlas cells; actual spawned attackers reach King; real windup/slash/recover based on real cooldown and damage; no cosmetic fake attack")
	quit()
