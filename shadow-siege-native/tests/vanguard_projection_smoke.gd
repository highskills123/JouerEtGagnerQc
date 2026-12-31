extends SceneTree
func _initialize()->void:call_deferred("run")
func cmd(m:SiegeVanguardMatch,seat:int,op:String,args:Dictionary={})->Dictionary:
	var p:Dictionary={"op":op,"seq":m.next_seq[seat]};p.merge(args);return m.submit(seat,p)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for n in [1,4]:
		var m:=SiegeVanguardMatch.new(data,n)
		for seat in range(n*2):
			assert(cmd(m,seat,"recruit",{"slot":6,"kind":"bulwark"}).ok and cmd(m,seat,"recruit",{"slot":8,"kind":"ranger"}).ok)
		assert(cmd(m,0,"worker").ok)
		var b:=m.boards[0] as SiegeVanguardBoard
		var g:=SiegeVanguardProjection.geometry(b);var f:=SiegeVanguardProjection.snapshot(m,0)
		assert(g.protocol==SiegeVanguardProjection.PROTOCOL and g.team_size==n and g.routes.size()==n and g.formation_slots.size()==n)
		assert(f.fighters.size()==n*2 and f.heroes.is_empty() and f.towers.is_empty() and not f.has("shrine_guardian"))
		assert(f.vanguard.workers==1 and f.vanguard.ember_rate==110 and f.vanguard.embers==0 and f.gold==b.seat_gold[0])
		assert(not f.has("rival_fighters") and not f.has("rival_gold") and not f.has("rival_embers"))
		assert(f.fighters.all(func(row):return row.owner in range(n) and row.mode=="idle" and row.has("forge_cost")== (int(row.owner)==0)))
		f.fighters[0].hp=1;f.vanguard.roles.bulwark.hp=1;g.formation_slots[0].clear()
		assert(b.fighters[0].hp==450 and SiegeVanguardBoard.ROLES.bulwark.hp==450 and not b.formation_slots(0).is_empty())
		for seat in range(n*2):assert(cmd(m,seat,"ready").ok)
		m.advance_tick();var moved:=false;var attacking:=false;var hit:=false
		for i in range(2500):
			m.advance_tick()
			var frame:=SiegeVanguardProjection.snapshot(m,0)
			for row in frame.fighters:
				if row.mode=="walk":moved=true
				if row.mode=="attack":attacking=true
				if row.hp<row.max_hp:hit=true
			if m.phase!="wave":break
		assert(moved and attacking and hit and b.fighter_hits>0)
		assert(SiegeVanguardProjection.snapshot(m,n).team==1 and SiegeVanguardProjection.snapshot(m,n).vanguard.workers==0)
	print("NATIVE_VANGUARD_PROJECTION PASS actual 1/4 own-team warrior animation and HP, private gold/Ember/workers, no ghost hero or rival data, detached copies")
	quit()
