extends SceneTree
const Practice=preload("res://pvp/ranked_team_practice.gd")
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,size:int,level:String)->void:
	var p=Practice.new(data,size,0,SiegeRankedDuel.RULESET,level)
	var g:RefCounted=p.game
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		assert(p.human_action("place",{"x":cell.x,"y":cell.y,"kind":"spirit"}).ok)
		p.advance_tick()
	assert(p.human_action("ready").ok)
	var received:=false;var first_wave_seen:=false
	for i in range(SiegeRankedDuel.MAX_TICKS):
		p.advance_tick()
		var own:SiegeBattle=g.board_for(0)
		if own.phase=="build":
			first_wave_seen=true
			var event:Dictionary=p.state().get("support",{}).get("last",{})
			if not event.is_empty() and int(event.to)==0:
				assert(event.from>0 and event.from<size and event.grant==60 and event.cost==75)
				if not received:assert(own.gold>=p.cheapest_upgrade(own))
				received=true
			for t in own.towers:
				var cell:=Vector2i(t.cell);var price:=own.upgrade_price(cell)
				if price>0 and price<=own.gold:assert(p.human_action("upgrade",{"x":cell.x,"y":cell.y}).ok)
		if g.finished:break
	assert(g.finished and first_wave_seen and not p.result().ranked)
	if level=="veteran":
		assert(received and not p.accepted_bot_aid.is_empty())
		var sent:Dictionary={};var delivered:Dictionary={}
		for e in p.accepted_bot_aid:
			assert(e.from!=0 and e.from!=e.to and g.team_of(e.from)==g.team_of(e.to) and e.wave in [1,2] and e.cost==75 and e.grant==60)
			var sender:=Vector2i(e.from,e.wave);var receiver:=Vector2i(e.to,e.wave)
			assert(not sent.has(sender) and not delivered.has(receiver))
			sent[sender]=true;delivered[receiver]=true
	else:assert(not received and p.accepted_bot_aid.is_empty())
	print("VETERAN_AID_ACTUAL ",size,"v",size," ",level," transfers ",p.accepted_bot_aid," score ",g.result.team_scores)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	play(data,2,"standard");play(data,2,"veteran");play(data,4,"veteran")
	print("NATIVE_VETERAN_TEAM_AID PASS real earned-gold support enabling legal upgrade, both teams, same wave, capped ledger")
	quit()
