extends SceneTree
func _initialize()->void:call_deferred("run")
func cmd(m:SiegeLegionMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var command:=extra.duplicate();command.op=op;command.seq=m.next_seq[seat];return bool(m.submit(seat,command).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeLegionMatch.new(data,"free",17,6,1)
	assert(cmd(m,0,"recruit",{"slot":10,"kind":"frostbow"}) and cmd(m,0,"recruit",{"slot":20,"kind":"bulwark"}))
	assert(cmd(m,1,"recruit",{"slot":10,"kind":"ranger"}))
	var actors:=SiegeLegionActors.new()
	var unit:Dictionary=SiegeLegionProjection.snapshot(m,0).own_fighters[0]
	assert(unit.kind=="frostbow" and unit.mode=="idle")
	var idle:=actors.fighter_texture(unit) as AtlasTexture
	assert(idle.atlas.resource_path=="res://assets/legion-frostbow-atlas.webp" and idle.region.position==Vector2.ZERO and idle.atlas.get_width()==1536)
	for seat in range(2):assert(cmd(m,seat,"ready"))
	var walk:Dictionary={};var attacks:Dictionary={};var real_release:=false;var arrow_flight:=false
	var b:=m.boards[0] as SiegeLegionBoard;var launches:=0
	for tick in range(12000):
		m.advance_tick()
		var f:=SiegeLegionProjection.snapshot(m,0)
		for actor in f.own_fighters:
			if actor.kind!="frostbow":continue
			var mode:String=actor.mode;var pose:int=actor.pose;var texture:=actors.fighter_texture(actor) as AtlasTexture
			if mode=="walk":
				assert(texture.region.position==Vector2((1+pose)%3,floori(float(1+pose)/3))*512);walk[pose]=true
			if mode=="attack":
				assert(texture.region.position==Vector2((5+pose)%3,floori(float(5+pose)/3))*512);attacks[pose]=true
				if b.ranged_launches>launches:
					assert(pose==2);real_release=true;launches=b.ranged_launches
		for arrow in b.arrows:
			if arrow.source.role=="frostbow" and arrow.source.type=="spirit" and arrow.position.distance_to(arrow.origin)>.02:arrow_flight=true
		if walk.size()>=3 and attacks.size()>=3 and real_release and arrow_flight and b.ranged_impacts>0:break
		if m.finished:break
	assert(walk.size()>=3 and attacks.size()>=3 and real_release and arrow_flight and b.ranged_impacts>0)
	actors.free()
	print("LEGION_FROSTBOW_ANIMATION PASS nine original winter ranger frames, actual draw/release pose synchronized to launched arrow, moving projectile and real impact")
	quit()
