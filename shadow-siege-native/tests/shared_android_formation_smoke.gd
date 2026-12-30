extends SceneTree
const FOUR:Array[Vector2i]=[Vector2i(2,9),Vector2i(2,8),Vector2i(4,9),Vector2i(5,9),Vector2i(6,9)]
const TWO:Array[Vector2i]=[Vector2i(1,5),Vector2i(2,5),Vector2i(2,4),Vector2i(3,7)]
func _initialize()->void:call_deferred("run")
func ordinary(catalog:Dictionary,wars:bool)->void:
	var c:SiegeSharedPracticeClient=SiegeTowerWarsPracticeClient.new("user://formation-wars-unused.json") if wars else SiegeSharedPracticeClient.new("user://formation-siege-unused.json")
	c.initialize_practice(catalog);assert(c.request_shared_queue(2 if wars else 4))
	for p in (TWO if wars else FOUR):assert(c.shared_action("place",{"kind":"spirit","x":p.x,"y":p.y}))
	var saw_boss:=false;var saw_incoming:=false;var sent:=false
	for tick in range(SiegeSharedMatch.MAX_TICKS):
		if c.game==null:break
		if c.game.phase=="build" and c.shared_state.phase=="build":
			if wars and int(c.shared_state.wave)==1 and not sent:
				var gold:=int(c.shared_state.gold)
				assert(c.shared_action("send",{"kind":"hound","gate":1}) and c.shared_action("send",{"kind":"scout","gate":0}))
				assert(int(c.shared_state.gold)==gold-210);sent=true
			if not c.game.ready.has(0):assert(c.shared_action("ready"))
		c.advance_local(1.0/30.0)
		for e in c.shared_state.enemies:
			if e.kind=="sovereign":saw_boss=true
			if e.get("sent",false):saw_incoming=true
	assert(c.game==null and saw_boss and not c.shared_result.is_empty())
	if wars:assert(sent and saw_incoming and c.shared_result.team_sent[0]>=2 and c.shared_result.team_sent[1]>0)
	else:assert(c.shared_result.team_size==4)
	print("SHARED_ANDROID_FORMATION ",wars," ",c.shared_result)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	ordinary(catalog,false);ordinary(catalog,true)
	print("NATIVE_SHARED_ANDROID_FORMATION PASS exact legal device formations, genuine 4v4 wave/boss and paid Tower Wars sends")
	quit()
