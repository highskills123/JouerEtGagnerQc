extends SceneTree
func _initialize()->void:call_deferred("run")
func cmd(m:SiegeLegionMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var command:=extra.duplicate();command.op=op;command.seq=m.next_seq[seat];return bool(m.submit(seat,command).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeLegionMatch.new(data,"free",17,6,1)
	assert(cmd(m,0,"recruit",{"slot":10,"kind":"ironclad"}) and cmd(m,1,"recruit",{"slot":10,"kind":"vanguard"}))
	var actors:=SiegeLegionActors.new()
	var unit:Dictionary=SiegeLegionProjection.snapshot(m,0).own_fighters[0]
	assert(unit.kind=="ironclad" and unit.mode=="idle" and int(unit.max_hp)==520)
	var idle:=actors.fighter_texture(unit) as AtlasTexture
	assert(idle.atlas.resource_path=="res://assets/legion-ironclad-atlas.webp" and idle.region.position==Vector2.ZERO and idle.atlas.get_width()==1536)
	assert(SiegeVanguardBoard.role_tier_stats("ironclad",1).block==2)
	for seat in range(2):assert(cmd(m,seat,"ready"))
	var walk:Dictionary={};var attacks:Dictionary={};var real_impact:=false;var blocks:=0
	var b:=m.boards[0] as SiegeLegionBoard;var hits:=0
	for tick in range(12000):
		m.advance_tick()
		var f:=SiegeLegionProjection.snapshot(m,0)
		for actor in f.own_fighters:
			var mode:String=actor.mode;var pose:int=actor.pose;var texture:=actors.fighter_texture(actor) as AtlasTexture
			if mode=="walk":
				assert(texture.region.position==Vector2((1+pose)%3,floori(float(1+pose)/3))*512);walk[pose]=true
			if mode=="attack":
				assert(texture.region.position==Vector2((5+pose)%3,floori(float(5+pose)/3))*512);attacks[pose]=true
				if b.fighter_hits>hits:assert(pose==2);real_impact=true;hits=b.fighter_hits
		blocks=maxi(blocks,b.engaged.size());assert(b.engaged.size()<=2)
		if walk.size()>=3 and attacks.size()>=3 and real_impact and blocks>0:break
		if m.finished:break
	assert(walk.size()>=3 and attacks.size()>=3 and real_impact and blocks>0 and b.fighter_hits>0 and b.ranged_launches==0)
	actors.free()
	print("LEGION_IRONCLAD_ANIMATION PASS nine original shield/hammer frames, actual tank block/footfall, melee hit at true pose 2")
	quit()
