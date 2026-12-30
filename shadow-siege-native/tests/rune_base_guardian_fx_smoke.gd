extends SceneTree
func _initialize()->void:call_deferred("run")
const KINDS:Dictionary={"prism":"prism_beam","thunder":"thunder_cast","glacier":"glacier_strike","tide":"tide_pulse"}
func first_seed(data:Dictionary,kind:String)->int:
	for seed in range(1,200):
		var b:=SiegeRuneDraftBattle.new(data,seed,false)
		if kind in b.offers:return seed
	return -1
func first_placement(a:SiegeRuneDraftArena,b:SiegeRuneDraftBattle,kind:String)->Vector2i:
	var best:=Vector2i(-1,-1);var score:float=-1
	var reach:=float(b.data.towers[kind].range)
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var p:=Vector2i(x,y)
			if not a.build_hint(p) or not a.visible_cell(p):continue
			var n:float=0
			for point in b.path:
				if Vector2(p).distance_to(point)<=reach:n+=1
			if n>score:score=n;best=p
	assert(score>0)
	return best
func play(data:Dictionary,kind:String)->void:
	var seed:=first_seed(data,kind);assert(seed>0)
	var b:=SiegeRuneDraftBattle.new(data,seed,false);assert(b.choose_guardian(kind))
	var a:=SiegeRuneDraftArena.new();root.add_child(a);a.size=Vector2(692,825);await process_frame
	a.setup_battle(b);await process_frame
	var cell:=first_placement(a,b,kind);assert(cell.x>=0 and b.place(cell,kind))
	assert(b.gold==520-int(data.towers[kind].cost) and b.begin_wave())
	var saw:=false
	for i in range(4000):
		b.step(1.0/30.0);a.refresh_battle()
		for f in a.state.effects:
			if f.kind!=KINDS[kind] or float(f.time)<=0.0:continue
			if kind in ["prism","thunder"]:
				var beam:=a.actors.guardian_beam_marker(f)
				assert(not beam.is_empty() and beam.points[-1].is_equal_approx(a.actors.at(f.target)))
			else:
				var surface:=a.actors.guardian_surface_marker(f)
				assert(not surface.is_empty() and surface.kind==f.kind and surface.target.is_equal_approx(a.actors.at(f.target)))
				var art:=a.actors.texture(surface.art)
				assert(art!=null and art.get_size()==Vector2(768,768))
				if kind=="tide":assert(is_equal_approx(surface.radius,float(f.radius)) and surface.radius>0)
				else:assert(surface.art=="glacier-slash-vfx")
			saw=true;break
		if saw or b.phase!="wave":break
	assert(saw)
	print("RUNE_BASE_GUARDIAN_FX_REAL ",kind," seed ",seed," placement ",cell," actual ",KINDS[kind])
	a.queue_free();await process_frame
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for kind in KINDS:await play(data,kind)
	print("NATIVE_RUNE_BASE_GUARDIAN_FX PASS four actual independent legal seeded first-wave guardian contacts, painted surface and real beam endpoints")
	quit()
